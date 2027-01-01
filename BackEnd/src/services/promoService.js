import { AppError } from '../middlewares/errorHandler.js';
import { verifyHs256Jwt } from '../utils/jwt.js';
import { getUserId } from './identity.js';

const MAX_DISCOUNT = 20_000;

function promoError(code, message) {
  throw new AppError(422, code, message);
}

function computeDiscount(promo, serviceCode, eligibleAmount, totalAmount, now = Date.now()) {
  if (!promo || !promo.is_active) promoError('PROMO_UNAVAILABLE', 'Kode Promo tidak tersedia.');
  if (promo.starts_at && now < new Date(promo.starts_at).getTime()) promoError('PROMO_NOT_STARTED', 'Masa berlaku Promo belum dimulai.');
  if (promo.ends_at && now >= new Date(promo.ends_at).getTime()) promoError('PROMO_EXPIRED', 'Masa berlaku Promo telah berakhir.');
  if (!promo.service_codes?.includes(serviceCode)) promoError('PROMO_SERVICE_INELIGIBLE', 'Promo tidak berlaku untuk layanan ini.');
  if (eligibleAmount < Number(promo.minimum_order ?? 0)) promoError('PROMO_MINIMUM_NOT_MET', 'Nilai pesanan belum memenuhi minimum Promo.');
  const value = Number(promo.discount_value);
  if (!Number.isFinite(value) || value <= 0) promoError('PROMO_RULE_INVALID', 'Aturan diskon Promo belum lengkap.');
  const rawDiscount = ['FIXED', 'DISCOUNT'].includes(promo.discount_type)
    ? value
    : promo.discount_type === 'PERCENT'
      ? Math.floor(eligibleAmount * value / 100)
      : NaN;
  if (!Number.isFinite(rawDiscount)) promoError('PROMO_RULE_INVALID', 'Jenis diskon Promo tidak valid.');
  const discount = Math.min(Math.floor(rawDiscount), MAX_DISCOUNT, Math.floor(eligibleAmount));
  if (discount < 1 || totalAmount - discount < 1) promoError('PROMO_AMOUNT_INVALID', 'Diskon Promo tidak dapat diterapkan pada nilai pesanan ini.');
  return discount;
}

async function getPromo(connection, code, { lock = false } = {}) {
  const [[promo]] = await connection.execute(
    `SELECT id, code, is_active, starts_at, ends_at, discount_type, discount_value,
            minimum_order, usage_limit, service_codes
       FROM promos WHERE code = $1 ${lock ? 'FOR UPDATE' : ''}`,
    [String(code).trim().toUpperCase()]
  );
  return promo;
}

export async function quotePromo({ db, code, userId, serviceCode, eligibleAmount, totalAmount }) {
  if (!code) return null;
  const [[promo]] = await db.query(
    `SELECT id, code, is_active, starts_at, ends_at, discount_type, discount_value,
            minimum_order, usage_limit, service_codes
       FROM promos WHERE code = $1`, [String(code).trim().toUpperCase()]
  );
  if (!promo) promoError('PROMO_UNAVAILABLE', 'Kode Promo tidak tersedia.');
  const discountAmount = computeDiscount(promo, serviceCode, eligibleAmount, totalAmount);
  const [[prior]] = await db.query(
    `SELECT 1 FROM promo_redemptions WHERE promo_id = $1 AND user_id = $2 LIMIT 1`, [promo.id, userId]
  );
  if (prior) promoError('PROMO_ALREADY_USED', 'Akun ini sudah pernah menggunakan Promo tersebut.');
  if (promo.usage_limit != null) {
    const [[usage]] = await db.query(
      `SELECT COUNT(*)::int AS used FROM promo_redemptions WHERE promo_id = $1 AND status IN ('RESERVED', 'CAPTURED')`, [promo.id]
    );
    if (Number(usage.used) >= Number(promo.usage_limit)) promoError('PROMO_QUOTA_EXHAUSTED', 'Kuota Promo telah habis.');
  }
  return { promoId: String(promo.id), code: promo.code, discountAmount };
}

export async function listCustomerPromos({ db, req }) {
  const userId = await getUserId(db, req.auth);
  const { serviceCode = null, page = 1, limit = 20 } = req.validated?.query ?? {};
  const values = [userId];
  let serviceFilter = '';
  if (serviceCode) {
    values.push(serviceCode);
    serviceFilter = `AND $2 = ANY(p.service_codes)`;
  }
  values.push(limit, (page - 1) * limit);
  const limitIndex = values.length - 1;
  const offsetIndex = values.length;
  const [rows] = await db.query(
    `SELECT p.id, p.code, p.title, p.terms, p.starts_at, p.ends_at,
            p.discount_type, p.discount_value, p.minimum_order, p.usage_limit,
            p.service_codes,
            CASE WHEN p.usage_limit IS NULL THEN NULL
                 ELSE GREATEST(p.usage_limit - COUNT(r.id) FILTER (WHERE r.status IN ('RESERVED', 'CAPTURED')), 0)
            END AS remaining_uses
       FROM promos p
       LEFT JOIN promo_redemptions r ON r.promo_id = p.id
      WHERE p.is_active = TRUE AND (p.starts_at IS NULL OR p.starts_at <= NOW())
        AND (p.ends_at IS NULL OR p.ends_at > NOW())
        ${serviceFilter}
        AND NOT EXISTS (SELECT 1 FROM promo_redemptions own WHERE own.promo_id = p.id AND own.user_id = $1)
      GROUP BY p.id
     HAVING p.usage_limit IS NULL OR COUNT(r.id) FILTER (WHERE r.status IN ('RESERVED', 'CAPTURED')) < p.usage_limit
      ORDER BY p.ends_at NULLS LAST, p.created_at DESC
      LIMIT $${limitIndex} OFFSET $${offsetIndex}`, values
  );
  return {
    data: rows.map((row) => ({
      id: String(row.id), code: row.code, title: row.title, terms: row.terms,
      startsAt: row.starts_at, endsAt: row.ends_at, discountType: row.discount_type,
      discountValue: Number(row.discount_value), minimumOrder: Number(row.minimum_order ?? 0),
      serviceCodes: row.service_codes, remainingUses: row.remaining_uses == null ? null : Number(row.remaining_uses),
    })),
  };
}

export async function validatePromoEstimate({ db, req }) {
  const config = req.app?.locals?.config;
  const userId = String(await getUserId(db, req.auth));
  const verified = verifyHs256Jwt(req.body.estimateRef, config.auth.accessSecret, {
    issuer: config.auth.issuer || undefined,
  });
  const estimate = verified.valid ? verified.payload : null;
  if (!estimate || estimate.sub !== userId) {
    throw new AppError(422, 'ESTIMATE_INVALID_OR_EXPIRED', 'Minta estimasi baru sebelum memvalidasi Promo.');
  }
  if (estimate.promo) {
    throw new AppError(409, 'PROMO_ALREADY_APPLIED', 'Estimasi ini sudah memakai satu Promo. Promo tidak dapat ditumpuk.');
  }
  const snapshot = estimate.typ === 'order_estimate'
    ? estimate.fare
    : estimate.typ === 'cr001_checkout_estimate'
      ? estimate.fareSnapshot
      : null;
  const serviceCode = estimate.serviceCode;
  if (!snapshot || !['OJEK', 'MOBIL', 'FOOD', 'DELIVERY'].includes(serviceCode) || !Number.isSafeInteger(snapshot.totalFare)) {
    throw new AppError(422, 'ESTIMATE_INVALID_OR_EXPIRED', 'Estimasi tidak memuat rincian layanan dan tarif yang valid.');
  }
  const eligibleAmount = serviceCode === 'FOOD'
    ? snapshot.subtotal
    : serviceCode === 'DELIVERY'
      ? snapshot.deliveryFare
      : snapshot.totalFare;
  if (!Number.isSafeInteger(eligibleAmount) || eligibleAmount <= 0) {
    throw new AppError(422, 'ESTIMATE_INVALID_OR_EXPIRED', 'Dasar nilai Promo pada estimasi tidak valid.');
  }
  const promo = await quotePromo({
    db, code: req.body.promoCode, userId, serviceCode,
    eligibleAmount, totalAmount: snapshot.totalFare,
  });
  return {
    data: {
      code: promo.code,
      discountAmount: promo.discountAmount,
      baseTotal: snapshot.totalFare,
      payableTotal: snapshot.totalFare - promo.discountAmount,
      serviceCode,
      reserved: false,
    },
  };
}

export async function reservePromo(connection, { code, userId, orderId, serviceCode, eligibleAmount, totalAmount, expectedPromo }) {
  if (!code) return null;
  const promo = await getPromo(connection, code, { lock: true });
  if (!promo) promoError('PROMO_UNAVAILABLE', 'Kode Promo tidak tersedia.');
  const discountAmount = computeDiscount(promo, serviceCode, eligibleAmount, totalAmount);
  if (expectedPromo && (String(promo.id) !== String(expectedPromo.promoId) || discountAmount !== Number(expectedPromo.discountAmount))) {
    promoError('PROMO_QUOTE_CHANGED', 'Aturan atau kuota Promo berubah. Minta estimasi baru.');
  }
  const [[prior]] = await connection.execute(
    `SELECT 1 FROM promo_redemptions WHERE promo_id = $1 AND user_id = $2 LIMIT 1`, [promo.id, userId]
  );
  if (prior) promoError('PROMO_ALREADY_USED', 'Akun ini sudah pernah menggunakan Promo tersebut.');
  if (promo.usage_limit != null) {
    const [[usage]] = await connection.execute(
      `SELECT COUNT(*)::int AS used FROM promo_redemptions WHERE promo_id = $1 AND status IN ('RESERVED', 'CAPTURED')`, [promo.id]
    );
    if (Number(usage.used) >= Number(promo.usage_limit)) promoError('PROMO_QUOTA_EXHAUSTED', 'Kuota Promo telah habis.');
  }
  await connection.execute(
    `INSERT INTO promo_redemptions (promo_id, order_id, user_id, amount, status)
     VALUES ($1, $2, $3, $4, 'RESERVED')`, [promo.id, orderId, userId, discountAmount]
  );
  return { promoId: String(promo.id), code: promo.code, discountAmount };
}

export async function updatePromoRedemption(connection, orderId, status, { from = ['RESERVED'], reason = null } = {}) {
  await connection.execute(
    `UPDATE promo_redemptions SET status = $1, updated_at = NOW(), status_reason = $2
      WHERE order_id = $3 AND status = ANY($4::varchar[])`, [status, reason, orderId, from]
  );
}

export async function capturePromoIfPaid(connection, orderId) {
  await connection.execute(
    `UPDATE promo_redemptions r SET status = 'CAPTURED', updated_at = NOW()
      FROM orders o WHERE r.order_id = o.id AND o.id = $1 AND r.status = 'RESERVED'
        AND o.payment_status = 'PAID' AND o.status IN ('COMPLETED', 'DELIVERED')`, [orderId]
  );
}

export async function reversePromoForFullRefund(connection, orderId, reason = 'FULL_REFUND') {
  const [[redemption]] = await connection.execute(
    `SELECT r.id, r.promo_id, r.status FROM promo_redemptions r
      WHERE r.order_id = $1 FOR UPDATE`, [orderId]
  );
  if (!redemption || redemption.status === 'REVERSED') return false;
  if (!['RESERVED', 'CAPTURED'].includes(redemption.status)) {
    return false;
  }
  await connection.execute(
    `UPDATE promo_redemptions SET status = 'REVERSED', status_reason = $1, updated_at = NOW()
      WHERE id = $2`, [reason, redemption.id]
  );
  await connection.execute(
    `INSERT INTO audit_logs (actor_id, actor_role, action, target_type, target_id, metadata)
     SELECT NULL, 'system', 'PROMO_REDEMPTION_REVERSED', 'promo_redemption', $1, $2::jsonb`,
    [String(redemption.id), JSON.stringify({ orderId: String(orderId), promoId: String(redemption.promo_id), reason })]
  );
  return true;
}
