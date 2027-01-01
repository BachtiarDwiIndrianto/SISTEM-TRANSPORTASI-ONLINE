import { randomUUID } from 'node:crypto';
import { LOCAL_MOCK_PAYMENT_METHODS, LOCAL_MOCK_PAYMENT_RESULTS, PAYMENT_METHODS } from '../config/constants.js';
import { calculateFare } from '../config/tariff.js';
import { AppError } from '../middlewares/errorHandler.js';
import { createMidtransCheckout, isMidtransRuntimeReady, verifyMidtransNotification } from '../integrations/payments/midtrans.js';
import { signHs256Jwt, verifyHs256Jwt } from '../utils/jwt.js';
import { isValidPhone } from '../utils/validators.js';
import { getDriverRecord, getUserId } from './identity.js';
import { assertServiceReleased, isLocalSimulationEnabled } from './orderService.js';
import { getRouteDistanceMeters } from './osrmRouteService.js';
import { capturePromoIfPaid, quotePromo, reservePromo, reversePromoForFullRefund } from './promoService.js';
import { finalizeDriverEarning } from './earningsService.js';

const FOOD_SERVICE = 'FOOD';
const DELIVERY_SERVICE = 'DELIVERY';

function assertDigitalPaymentReady(config) {
  if (!isMidtransRuntimeReady(config)) {
    throw new AppError(503, 'PAYMENT_PROVIDER_NOT_CONFIGURED', 'Gateway pembayaran belum dikonfigurasi di server.');
  }
  if (!Number.isInteger(config.integrations.midtransMaxAttempts) || config.integrations.midtransMaxAttempts < 1) {
    throw new AppError(503, 'PAYMENT_RETRY_POLICY_NOT_CONFIGURED', 'Atur MIDTRANS_MAX_ATTEMPTS sebelum membuka checkout digital.');
  }
}

function assertLocalPaymentMockReady(config) {
  if (config?.isProduction || !config?.runtime?.allowLocalPaymentMock) {
    throw new AppError(503, 'LOCAL_PAYMENT_MOCK_NOT_ENABLED', 'Adapter pembayaran simulasi lokal belum diaktifkan di server.');
  }
  const maxAttempts = config?.integrations?.midtransMaxAttempts;
  if (!Number.isInteger(maxAttempts) || maxAttempts < 1) {
    throw new AppError(503, 'PAYMENT_RETRY_POLICY_NOT_CONFIGURED', 'Atur MIDTRANS_MAX_ATTEMPTS sebelum membuka checkout digital.');
  }
  return maxAttempts;
}

function assertCheckoutEnabled(config) {
  const localSimulation = isLocalSimulationEnabled(config);
  if (!localSimulation && !config?.runtime?.allowCr001PilotActivation) {
    throw new AppError(503, 'CR001_PILOT_NOT_READY', 'Checkout Makanan dan Kirim masih ditahan sampai checklist pilot disetujui dan lulus.', [
      { gateIds: ['CR001-TBD-01', 'CR001-TBD-03', 'CR001-TBD-04', 'CR001-TBD-06', 'CR001-TBD-08/09', 'CR001-TBD-10', 'CR001-TBD-11'], active: false },
    ]);
  }
  if (!config?.runtime?.allowFoodDeliveryCheckout) {
    throw new AppError(503, 'CHECKOUT_NOT_ENABLED', 'Checkout Makanan dan Kirim belum dibuka untuk pilot.');
  }
  if (config?.integrations?.mapProvider !== 'osrm' || !config.integrations.mapRoutingBaseUrl) {
    throw new AppError(503, 'ROUTE_PROVIDER_NOT_CONFIGURED', 'Layanan rute belum dikonfigurasi di server.');
  }
  if (localSimulation) assertLocalPaymentMockReady(config);
  else assertDigitalPaymentReady(config);
}

function parsePositiveNumber(value, field, maximum) {
  const number = Number(value);
  if (!Number.isFinite(number) || number <= 0 || number > maximum) {
    throw new AppError(422, 'CHECKOUT_VALIDATION_FAILED', `${field} berada di luar batas pilot.`, [{ field, maximum }]);
  }
  return number;
}

async function getFoodQuote({ db, config, userId, body }) {
  const merchantId = body.merchantId;
  const [merchants] = await db.query(
    `SELECT id, name, latitude, longitude FROM merchants
      WHERE id = $1 AND is_active_for_new_orders = TRUE LIMIT 1`,
    [merchantId]
  );
  const merchant = merchants[0];
  if (!merchant) throw new AppError(422, 'MERCHANT_UNAVAILABLE', 'Merchant tidak aktif atau tidak ditemukan.');
  if (merchant.latitude == null || merchant.longitude == null) {
    throw new AppError(422, 'MERCHANT_LOCATION_MISSING', 'Lokasi merchant harus diatur sebelum menerima pesanan.');
  }

  const requestedItems = body.items;
  const menuIds = requestedItems.map((item) => Number(item.menuItemId));
  const [menuRows] = await db.query(
    `SELECT id, name, price FROM menu_items
      WHERE merchant_id = $1 AND is_available = TRUE AND price > 0
        AND price = TRUNC(price) AND id = ANY($2::bigint[])`,
    [merchantId, menuIds]
  );
  if (menuRows.length !== requestedItems.length) {
    throw new AppError(422, 'MENU_ITEM_UNAVAILABLE', 'Ada item menu yang sudah tidak tersedia atau berubah.');
  }
  const menuById = new Map(menuRows.map((row) => [String(row.id), row]));
  const lines = requestedItems.map((item) => {
    const row = menuById.get(String(item.menuItemId));
    const unitPrice = Math.round(Number(row.price));
    return {
      menuItemId: String(row.id),
      name: row.name,
      quantity: item.quantity,
      unitPrice,
      lineTotal: unitPrice * item.quantity,
    };
  });
  const subtotal = lines.reduce((sum, line) => sum + line.lineTotal, 0);
  if (!Number.isSafeInteger(subtotal) || subtotal <= 0) {
    throw new AppError(422, 'ORDER_AMOUNT_INVALID', 'Total menu tidak valid.');
  }

  const pickup = {
    address: merchant.name,
    lat: Number(merchant.latitude),
    lng: Number(merchant.longitude),
  };
  const dropoff = body.dropoff;
  const route = await getRouteDistanceMeters({ config, pickup, dropoff });
  const deliveryFare = calculateFare('OJEK', route.distanceMeters / 1000);
  return {
    serviceCode: FOOD_SERVICE,
    pickup,
    dropoff,
    details: {
      merchantId: String(merchant.id),
      merchantName: merchant.name,
      items: lines,
      subtotal,
      note: typeof body.note === 'string' ? body.note.trim() : '',
    },
    fareSnapshot: {
      currency: 'IDR',
      serviceCode: FOOD_SERVICE,
      routeDistanceMeters: route.distanceMeters,
      subtotal,
      deliveryFare: deliveryFare.totalFare,
      serviceFee: 0,
      totalFare: subtotal + deliveryFare.totalFare,
      tariffVersion: deliveryFare.tariffVersion,
      encodedPolyline: route.encodedPolyline,
      routeProvider: route.routeProvider,
    },
  };
}

async function getDeliveryQuote({ config, body }) {
  const weightKg = parsePositiveNumber(body.weightKg, 'weightKg', 5);
  const dimensions = {
    lengthCm: parsePositiveNumber(body.lengthCm, 'lengthCm', 40),
    widthCm: parsePositiveNumber(body.widthCm, 'widthCm', 40),
    heightCm: parsePositiveNumber(body.heightCm, 'heightCm', 40),
  };
  const sortedDimensions = Object.values(dimensions).sort((a, b) => b - a);
  if (sortedDimensions[0] > 40 || sortedDimensions[1] > 30 || sortedDimensions[2] > 30) {
    throw new AppError(422, 'PACKAGE_DIMENSIONS_EXCEEDED', 'Batas dimensi paket adalah 40 × 30 × 30 cm.', [
      { field: 'dimensions', maximum: [40, 30, 30] },
    ]);
  }
  if (!isValidPhone(body.recipientPhone)) {
    throw new AppError(422, 'RECIPIENT_PHONE_INVALID', 'Nomor penerima harus memakai format internasional, misalnya +628123456789.');
  }
  const route = await getRouteDistanceMeters({ config, pickup: body.pickup, dropoff: body.dropoff });
  const fare = calculateFare('OJEK', route.distanceMeters / 1000);
  return {
    serviceCode: DELIVERY_SERVICE,
    pickup: body.pickup,
    dropoff: body.dropoff,
    details: {
      recipientName: body.recipientName.trim(),
      recipientPhone: body.recipientPhone.trim(),
      itemDescription: body.itemDescription.trim(),
      weightKg,
      ...dimensions,
    },
    fareSnapshot: {
      currency: 'IDR',
      serviceCode: DELIVERY_SERVICE,
      routeDistanceMeters: route.distanceMeters,
      deliveryFare: fare.totalFare,
      serviceFee: 0,
      totalFare: fare.totalFare,
      tariffVersion: fare.tariffVersion,
      encodedPolyline: route.encodedPolyline,
      routeProvider: route.routeProvider,
    },
  };
}

export async function createCheckoutEstimate({ db, req }) {
  const config = req.app?.locals?.config;
  assertCheckoutEnabled(config);
  const userId = String(await getUserId(db, req.auth));
  const quote = req.body.serviceCode === FOOD_SERVICE
    ? await getFoodQuote({ db, config, userId, body: req.body })
    : await getDeliveryQuote({ config, body: req.body });
  const promoCode = req.body.promoCode?.trim().toUpperCase() || null;
  const eligibleAmount = quote.serviceCode === FOOD_SERVICE
    ? quote.fareSnapshot.subtotal
    : quote.fareSnapshot.deliveryFare;
  const promo = promoCode
    ? await quotePromo({ db, code: promoCode, userId, serviceCode: quote.serviceCode, eligibleAmount, totalAmount: quote.fareSnapshot.totalFare })
    : null;
  if (promo) {
    quote.promo = promo;
    quote.fareSnapshot.promoDiscount = promo.discountAmount;
    quote.fareSnapshot.promoCode = promo.code;
    quote.fareSnapshot.payableTotal = quote.fareSnapshot.totalFare - promo.discountAmount;
  }
  const estimateRef = signHs256Jwt(
    { typ: 'cr001_checkout_estimate', sub: userId, ...quote },
    config.auth.accessSecret,
    { expiresInSeconds: 300, issuer: config.auth.issuer || undefined }
  );
  return {
    data: {
      estimateRef,
      serviceCode: quote.serviceCode,
      distanceMeters: quote.fareSnapshot.routeDistanceMeters,
      subtotal: quote.fareSnapshot.subtotal ?? 0,
      deliveryFee: quote.fareSnapshot.deliveryFare,
      total: quote.fareSnapshot.payableTotal ?? quote.fareSnapshot.totalFare,
      promo: promo ? { code: promo.code, discountAmount: promo.discountAmount } : null,
      currency: 'IDR',
      expiresInSeconds: 300,
      simulationMode: isLocalSimulationEnabled(config),
      paymentMethod: isLocalSimulationEnabled(config) ? PAYMENT_METHODS.QRIS : PAYMENT_METHODS.MIDTRANS,
      routeProvider: quote.fareSnapshot.routeProvider,
    },
    meta: { tariffVersion: quote.fareSnapshot.tariffVersion, routeProvider: quote.fareSnapshot.routeProvider },
  };
}

function verifyEstimate({ config, token, userId, serviceCode }) {
  const verified = verifyHs256Jwt(token, config.auth.accessSecret, {
    issuer: config.auth.issuer || undefined,
  });
  const quote = verified.valid ? verified.payload : null;
  if (!quote || quote.typ !== 'cr001_checkout_estimate' || quote.sub !== String(userId) || quote.serviceCode !== serviceCode) {
    throw new AppError(422, 'ESTIMATE_INVALID_OR_EXPIRED', 'Minta estimasi baru sebelum membuat pesanan.');
  }
  return quote;
}

export function resolveCheckoutPaymentMethod(config, body) {
  const allowedMethods = [PAYMENT_METHODS.CASH];
  if (isLocalSimulationEnabled(config)) {
    allowedMethods.push(...LOCAL_MOCK_PAYMENT_METHODS);
  }
  if (!config?.isProduction && config?.runtime?.allowRideCheckout && isMidtransRuntimeReady(config)) {
    allowedMethods.push(PAYMENT_METHODS.MIDTRANS);
  }
  const fallbackMethod = isLocalSimulationEnabled(config)
    ? PAYMENT_METHODS.QRIS
    : PAYMENT_METHODS.MIDTRANS;
  const requestedMethod = body?.paymentMethod
    ? String(body.paymentMethod).toUpperCase()
    : fallbackMethod;
  if (!allowedMethods.includes(requestedMethod)) {
    throw new AppError(422, 'PAYMENT_METHOD_NOT_SUPPORTED', 'Metode pembayaran belum didukung (TD-34).', [
      { gateId: 'TD-34', supportedMethods: allowedMethods },
    ]);
  }
  return requestedMethod;
}

async function createCr001Order({ db, req, serviceCode }) {
  const config = req.app?.locals?.config;
  assertCheckoutEnabled(config);
  const paymentMethod = resolveCheckoutPaymentMethod(config, req.body);
  const customerId = await getUserId(db, req.auth);
  const quote = verifyEstimate({ config, token: req.body.estimateRef, userId: customerId, serviceCode });
  const result = await db.withTransaction(async (connection) => {
    const [[existing]] = await connection.execute(
      `SELECT o.id, o.public_id, o.status, o.fare_snapshot, p.status AS payment_status,
              p.payment_url, p.provider_order_id
         FROM orders o LEFT JOIN payments p ON p.order_id = o.id
        WHERE o.idempotency_key = $1 AND o.customer_id = $2 LIMIT 1`,
      [req.idempotencyKey, customerId]
    );
    if (existing) return { ...existing, replayed: true };

    const publicId = `ORD-${randomUUID().slice(0, 8).toUpperCase()}`;
    const [[order]] = await connection.execute(
      `INSERT INTO orders
         (public_id, customer_id, service_code, pickup_lat, pickup_lng, dropoff_lat,
          dropoff_lng, status, payment_status, fare_snapshot, service_details, idempotency_key, note)
       VALUES ($1, $2, $3, $4, $5, $6, $7, 'CREATED', 'PENDING', $8::jsonb, $9::jsonb, $10, $11)
       RETURNING id, public_id, status, fare_snapshot`,
      [
        publicId, customerId, serviceCode,
        quote.pickup.lat, quote.pickup.lng, quote.dropoff.lat, quote.dropoff.lng,
        JSON.stringify(quote.fareSnapshot), JSON.stringify(quote.details), req.idempotencyKey,
        quote.details.note || null,
      ]
    );
    if (quote.promo) {
      const eligibleAmount = serviceCode === FOOD_SERVICE
        ? quote.fareSnapshot.subtotal
        : quote.fareSnapshot.deliveryFare;
      const reserved = await reservePromo(connection, {
        code: quote.promo.code,
        userId: customerId,
        orderId: order.id,
        serviceCode,
        eligibleAmount,
        totalAmount: quote.fareSnapshot.totalFare,
        expectedPromo: quote.promo,
      });
      if (quote.fareSnapshot.promoDiscount !== reserved.discountAmount) {
        throw new AppError(422, 'PROMO_QUOTE_CHANGED', 'Aturan atau kuota Promo berubah. Minta estimasi baru.');
      }
      await connection.execute(
        `UPDATE orders SET fare_snapshot = $1::jsonb WHERE id = $2`,
        [JSON.stringify(quote.fareSnapshot), order.id]
      );
    }
    await connection.execute(
      `INSERT INTO payments (order_id, method, status, amount)
       VALUES ($1, $2, 'PENDING', $3)`,
      [order.id, paymentMethod, quote.fareSnapshot.payableTotal ?? quote.fareSnapshot.totalFare]
    );
    if (serviceCode === FOOD_SERVICE) {
      for (const item of quote.details.items) {
        await connection.execute(
          'INSERT INTO food_order_items (order_id, menu_item_id, quantity) VALUES ($1, $2, $3)',
          [order.id, item.menuItemId, item.quantity]
        );
      }
    } else {
      await connection.execute(
        `INSERT INTO shipment_details
          (order_id, recipient_name, recipient_phone, item_description, weight_kg,
           length_cm, width_cm, height_cm)
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8)`,
        [order.id, quote.details.recipientName, quote.details.recipientPhone,
          quote.details.itemDescription, quote.details.weightKg, quote.details.lengthCm,
          quote.details.widthCm, quote.details.heightCm]
      );
    }
    await connection.execute(
      `INSERT INTO order_status_history (order_id, from_status, to_status, actor_role, note)
       VALUES ($1, NULL, 'CREATED', 'customer', 'Pesanan dibuat; pembayaran dilakukan setelah layanan selesai')`,
      [order.id]
    );
    return { ...order, replayed: false, customerId };
  });

  if (result.replayed) {
    return {
      data: {
        id: String(result.id), publicId: result.public_id, status: result.status,
        paymentStatus: result.payment_status, paymentUrl: result.payment_url,
        fareSnapshot: result.fare_snapshot,
      },
      meta: { replayed: true },
    };
  }

  return {
    data: {
      id: String(result.id), publicId: result.public_id, status: result.status,
      paymentStatus: 'PENDING', paymentMethod,
      paymentUrl: null, fareSnapshot: result.fare_snapshot,
    },
    meta: {
      replayed: false,
      paymentTiming: 'AFTER_SERVICE_COMPLETION',
      simulationMode: isLocalSimulationEnabled(config),
      paymentProvider:
        paymentMethod === PAYMENT_METHODS.MIDTRANS
          ? 'midtrans'
          : LOCAL_MOCK_PAYMENT_METHODS.includes(paymentMethod)
          ? 'local_mock'
          : null,
    },
  };
}

export async function createFoodOrder(context) {
  return createCr001Order({ ...context, serviceCode: FOOD_SERVICE });
}

export async function createDeliveryOrder(context) {
  return createCr001Order({ ...context, serviceCode: DELIVERY_SERVICE });
}

async function getCr001Order({ db, req, serviceCode }) {
  const [orders] = await db.query(
    `SELECT id, customer_id, driver_id, status, service_code, service_details
       FROM orders WHERE id = $1 AND service_code = $2 LIMIT 1`,
    [req.params.orderId, serviceCode]
  );
  const order = orders[0];
  if (!order) throw new AppError(404, 'ORDER_NOT_FOUND', 'Pesanan tidak ditemukan.');
  if (req.auth.role === 'customer') {
    const userId = await getUserId(db, req.auth);
    if (String(order.customer_id) !== String(userId)) {
      throw new AppError(404, 'ORDER_NOT_FOUND', 'Pesanan tidak ditemukan.');
    }
  } else if (req.auth.role === 'driver') {
    const driver = await getDriverRecord(db, req.auth);
    if (String(order.driver_id) !== String(driver.id)) {
      throw new AppError(404, 'ORDER_NOT_FOUND', 'Pesanan tidak ditemukan.');
    }
  }
  return order;
}

export async function getFoodOrderDetails({ db, req }) {
  const order = await getCr001Order({ db, req, serviceCode: FOOD_SERVICE });
  return {
    data: {
      orderId: String(order.id),
      status: order.status,
      ...order.service_details,
    },
  };
}

export async function getDeliveryOrderDetails({ db, req }) {
  const order = await getCr001Order({ db, req, serviceCode: DELIVERY_SERVICE });
  const [rows] = await db.query(
    `SELECT recipient_name, recipient_phone, item_description, weight_kg,
            length_cm, width_cm, height_cm, handover_name, handover_at, photo_ref
       FROM shipment_details WHERE order_id = $1 LIMIT 1`,
    [order.id]
  );
  const shipment = rows[0] ?? {};
  return {
    data: {
      orderId: String(order.id),
      status: order.status,
      recipientName: shipment.recipient_name ?? null,
      recipientPhone: shipment.recipient_phone ?? null,
      itemDescription: shipment.item_description ?? null,
      weightKg: shipment.weight_kg ?? null,
      lengthCm: shipment.length_cm ?? null,
      widthCm: shipment.width_cm ?? null,
      heightCm: shipment.height_cm ?? null,
      handoverName: shipment.handover_name ?? null,
      handoverAt: shipment.handover_at ?? null,
      handoverPhotoStatus: shipment.photo_ref === 'simulation-placeholder:no-photo-provided'
        ? 'SIMULATED_PLACEHOLDER'
        : shipment.photo_ref
          ? 'AVAILABLE'
          : null,
    },
  };
}

export async function saveDeliveryHandoverPhoto({ db, req, storage }) {
  const driver = await getDriverRecord(db, req.auth);
  const orderId = req.params.orderId;
  const [orders] = await db.query(
    `SELECT id, status FROM orders WHERE id = $1 AND driver_id = $2 AND service_code = 'DELIVERY' LIMIT 1`,
    [orderId, driver.id]
  );
  const order = orders[0];
  if (!order || !['IN_TRANSIT', 'DELIVERED'].includes(order.status)) {
    throw new AppError(404, 'DELIVERY_ORDER_NOT_FOUND', 'Pesanan Kirim aktif tidak ditemukan.');
  }
  const encoded = req.body?.fileBase64;
  const mimeType = req.body?.mimeType;
  if (typeof encoded !== 'string' || encoded.length > 7_000_000 || !['image/jpeg', 'image/png'].includes(mimeType)) {
    throw new AppError(422, 'HANDOVER_PHOTO_INVALID', 'Unggah foto JPG atau PNG maksimal 5 MB.');
  }
  const bytes = Buffer.from(encoded, 'base64');
  const saved = await storage.savePrivateObject({ bytes, mimeType, namespace: 'delivery-handover' });
  let replacedPhotoRef = null;
  try {
    await db.withTransaction(async (connection) => {
      const [[locked]] = await connection.execute(
        `SELECT o.status, s.photo_ref FROM orders o
           LEFT JOIN shipment_details s ON s.order_id = o.id
          WHERE o.id = $1 AND o.driver_id = $2 AND o.service_code = 'DELIVERY' FOR UPDATE OF o`,
        [orderId, driver.id]
      );
      if (!locked || !['IN_TRANSIT', 'DELIVERED'].includes(locked.status)) {
        throw new AppError(409, 'DELIVERY_ORDER_STATE_CHANGED', 'Status pesanan berubah sebelum bukti tersimpan.');
      }
      replacedPhotoRef = locked.photo_ref;
      await connection.execute(
        `UPDATE shipment_details SET handover_name = COALESCE(handover_name, recipient_name),
                handover_at = COALESCE(handover_at, NOW()), photo_ref = $1 WHERE order_id = $2`,
        [saved.storageRef, orderId]
      );
    });
  } catch (error) {
    await storage.deletePrivateObject(saved.storageRef).catch(() => {});
    throw error;
  }
  if (replacedPhotoRef && replacedPhotoRef !== saved.storageRef) {
    await storage.deletePrivateObject(replacedPhotoRef).catch(() => {});
  }
  return { data: { orderId: String(orderId), photoStatus: 'AVAILABLE' } };
}

export async function openDeliveryHandoverPhoto({ db, req, storage }) {
  const [rows] = await db.query(
    `SELECT o.customer_id, o.driver_id, s.photo_ref
       FROM orders o JOIN shipment_details s ON s.order_id = o.id
      WHERE o.id = $1 AND o.service_code = 'DELIVERY' LIMIT 1`,
    [req.params.orderId]
  );
  const row = rows[0];
  if (!row || !row.photo_ref || row.photo_ref.startsWith('simulation-placeholder:')) {
    throw new AppError(404, 'HANDOVER_PHOTO_NOT_FOUND', 'Foto bukti serah-terima tidak ditemukan.');
  }
  if (req.auth.role === 'customer') {
    const userId = await getUserId(db, req.auth);
    if (String(row.customer_id) !== String(userId)) throw new AppError(404, 'HANDOVER_PHOTO_NOT_FOUND', 'Foto bukti serah-terima tidak ditemukan.');
  } else if (req.auth.role === 'driver') {
    const driver = await getDriverRecord(db, req.auth);
    if (String(row.driver_id) !== String(driver.id)) throw new AppError(404, 'HANDOVER_PHOTO_NOT_FOUND', 'Foto bukti serah-terima tidak ditemukan.');
  } else if (req.auth.role !== 'admin') {
    throw new AppError(403, 'FORBIDDEN', 'Akun tidak dapat membuka bukti serah-terima.');
  }
  return storage.openPrivateStream(row.photo_ref);
}

export async function startMidtransPayment({ db, req }) {
  const config = req.app?.locals?.config;
  assertDigitalPaymentReady(config);
  const userId = await getUserId(db, req.auth);
  const maxAttempts = config.integrations.midtransMaxAttempts;
  if (!Number.isInteger(maxAttempts) || maxAttempts < 1) {
    throw new AppError(503, 'PAYMENT_RETRY_POLICY_NOT_CONFIGURED', 'Atur MIDTRANS_MAX_ATTEMPTS sebelum membuka checkout digital.');
  }

  const prepared = await db.withTransaction(async (connection) => {
    const [[order]] = await connection.execute(
      `SELECT o.id, o.public_id, o.customer_id, o.status AS order_status,
              p.id AS payment_id, p.method, p.status AS payment_status, p.amount,
              p.payment_url, p.provider_order_id
         FROM orders o JOIN payments p ON p.order_id = o.id
        WHERE o.id = $1 FOR UPDATE OF o, p`,
      [req.params.id]
    );
    if (!order) throw new AppError(404, 'ORDER_NOT_FOUND', 'Pesanan tidak ditemukan.');
    if (String(order.customer_id) !== String(userId)) throw new AppError(403, 'FORBIDDEN', 'Pesanan ini bukan milik Anda.');
    if (!['COMPLETED', 'DELIVERED'].includes(order.order_status)) {
      throw new AppError(409, 'PAYMENT_NOT_PAYABLE', 'Pembayaran digital tersedia setelah layanan selesai.');
    }
    if (order.payment_status === 'PAID') {
      return { paid: true, orderId: order.id, orderStatus: order.order_status };
    }
    if (order.method !== PAYMENT_METHODS.MIDTRANS) {
      throw new AppError(409, 'PAYMENT_METHOD_NOT_DIGITAL', 'Pesanan ini tidak menggunakan pembayaran digital.');
    }

    const [[latestAttempt]] = await connection.execute(
      `SELECT id, attempt_number, provider_order_id, status, payment_url, created_at, expires_at
         FROM payment_attempts WHERE order_id = $1
        ORDER BY attempt_number DESC LIMIT 1 FOR UPDATE`,
      [order.id]
    );
    if (latestAttempt?.status === 'PENDING' && latestAttempt.expires_at &&
        new Date(latestAttempt.expires_at).getTime() <= Date.now()) {
      await connection.execute(
        `UPDATE payment_attempts SET status = 'EXPIRED' WHERE id = $1 AND status = 'PENDING'`,
        [latestAttempt.id]
      );
      await connection.execute(
        `UPDATE payments SET status = 'EXPIRED', payment_url = NULL WHERE id = $1`,
        [order.payment_id]
      );
      await connection.execute(
        `UPDATE orders SET payment_status = 'EXPIRED' WHERE id = $1`,
        [order.id]
      );
      latestAttempt.status = 'EXPIRED';
      latestAttempt.payment_url = null;
    }
    if (latestAttempt?.status === 'PENDING' && latestAttempt.payment_url) {
      return {
        reused: true, orderId: order.id, orderStatus: order.order_status,
        paymentStatus: order.payment_status, paymentUrl: latestAttempt.payment_url,
        providerOrderId: latestAttempt.provider_order_id,
        attemptNumber: latestAttempt.attempt_number,
      };
    }
    if (latestAttempt?.status === 'CREATING') {
      const createdAt = new Date(latestAttempt.created_at).getTime();
      if (createdAt > Date.now() - 30_000) {
        throw new AppError(409, 'PAYMENT_ATTEMPT_IN_PROGRESS', 'Tautan pembayaran sedang dibuat. Muat ulang status sebentar lagi.');
      }
      await connection.execute(
        `UPDATE payment_attempts SET status = 'FAILED' WHERE id = $1 AND status = 'CREATING'`,
        [latestAttempt.id]
      );
      await connection.execute(
        `UPDATE payments SET status = 'FAILED', payment_url = NULL WHERE id = $1`,
        [order.payment_id]
      );
      await connection.execute(
        `UPDATE orders SET payment_status = 'FAILED' WHERE id = $1`,
        [order.id]
      );
    }
    if (latestAttempt && !['FAILED', 'EXPIRED', 'CANCELLED', 'CREATING'].includes(latestAttempt.status)) {
      throw new AppError(409, 'PAYMENT_NOT_RETRYABLE', 'Status percobaan pembayaran belum memungkinkan percobaan baru.');
    }

    const [[attemptCount]] = await connection.execute(
      'SELECT COUNT(*) AS total FROM payment_attempts WHERE order_id = $1',
      [order.id]
    );
    const attemptNumber = Number(attemptCount.total) + 1;
    if (attemptNumber > maxAttempts) {
      throw new AppError(409, 'PAYMENT_ATTEMPTS_EXHAUSTED', 'Batas percobaan pembayaran tercapai. Gunakan fallback Tunai atau hubungi Bantuan.');
    }
    const providerOrderId = `${order.public_id}-P${attemptNumber}-${randomUUID().slice(0, 8)}`;
    const expiresAt = new Date(Date.now() + 5 * 60 * 1000);
    await connection.execute(
      `INSERT INTO payment_attempts
         (order_id, attempt_number, provider_order_id, status, expires_at)
       VALUES ($1, $2, $3, 'CREATING', $4)`,
      [order.id, attemptNumber, providerOrderId, expiresAt]
    );
    await connection.execute(
      `UPDATE payments SET status = 'PROCESSING', provider_order_id = $1, payment_url = NULL
        WHERE id = $2`,
      [providerOrderId, order.payment_id]
    );
    await connection.execute(
      `UPDATE orders SET payment_status = 'PROCESSING' WHERE id = $1`,
      [order.id]
    );
    return {
      orderId: order.id, publicId: order.public_id, orderStatus: order.order_status,
      paymentId: order.payment_id, amount: Math.round(Number(order.amount)),
      providerOrderId, attemptNumber, expiresAt,
    };
  });

  if (prepared.paid || prepared.reused) {
    return { data: { ...prepared, paymentStatus: prepared.paid ? 'PAID' : 'PENDING' }, meta: { reused: Boolean(prepared.reused) } };
  }

  const [orderRows] = await db.query(
    `SELECT o.service_code, o.service_details, o.fare_snapshot
       FROM orders o WHERE o.id = $1 LIMIT 1`,
    [prepared.orderId]
  );
  const orderDetails = orderRows[0];
  const fare = orderDetails.fare_snapshot ?? {};
  const details = orderDetails.service_details ?? {};
  const itemDetails = orderDetails.service_code === FOOD_SERVICE
    ? [
        ...(details.items ?? []).map((item) => ({ id: item.menuItemId, price: item.unitPrice, quantity: item.quantity, name: String(item.name).slice(0, 50) })),
        { id: 'delivery-fee', price: fare.deliveryFare, quantity: 1, name: 'Ongkir Makanan' },
      ]
    : orderDetails.service_code === DELIVERY_SERVICE
    ? [{ id: 'delivery-fare', price: fare.totalFare, quantity: 1, name: 'Ongkir Kirim' }]
    : [{
      id: 'ride-fare',
      price: fare.totalFare,
      quantity: 1,
      name: orderDetails.service_code === 'MOBIL' ? 'Perjalanan Mobil' : 'Perjalanan Ojek',
    }];
  try {
    const checkout = await createMidtransCheckout({
      config,
      orderId: prepared.providerOrderId,
      amount: prepared.amount,
      itemDetails,
    });
    await db.withTransaction(async (connection) => {
      await connection.execute(
        `UPDATE payment_attempts SET status = 'PENDING', payment_url = $1, expires_at = $2
          WHERE provider_order_id = $3 AND status = 'CREATING'`,
        [checkout.redirectUrl, checkout.expiresAt, prepared.providerOrderId]
      );
      await connection.execute(
        `UPDATE payments SET status = 'PENDING', payment_url = $1
          WHERE id = $2 AND provider_order_id = $3 AND status = 'PROCESSING'`,
        [checkout.redirectUrl, prepared.paymentId, prepared.providerOrderId]
      );
      await connection.execute(
        `UPDATE orders SET payment_status = 'PENDING'
          WHERE id = $1 AND payment_status = 'PROCESSING'`,
        [prepared.orderId]
      );
    });
    return {
      data: {
        orderId: String(prepared.orderId), orderStatus: prepared.orderStatus,
        paymentStatus: 'PENDING', paymentUrl: checkout.redirectUrl,
        providerOrderId: prepared.providerOrderId, attemptNumber: prepared.attemptNumber,
        expiresAt: checkout.expiresAt,
      },
      meta: { reused: false },
    };
  } catch (error) {
    await db.withTransaction(async (connection) => {
      await connection.execute(
        `UPDATE payment_attempts SET status = 'FAILED'
          WHERE provider_order_id = $1 AND status = 'CREATING'`,
        [prepared.providerOrderId]
      );
      await connection.execute(
        `UPDATE payments SET status = 'FAILED', payment_url = NULL
          WHERE id = $1 AND provider_order_id = $2 AND status = 'PROCESSING'`,
        [prepared.paymentId, prepared.providerOrderId]
      );
      await connection.execute(
        `UPDATE orders SET payment_status = 'FAILED'
          WHERE id = $1 AND payment_status = 'PROCESSING'`,
        [prepared.orderId]
      );
    });
    throw error;
  }
}

export async function handleMidtransNotification({ db, req }) {
  const rawNotification = req.body;
  const notification = verifyMidtransNotification({
    config: req.app?.locals?.config,
    notification: req.body,
  });
  if (!notification) throw new AppError(401, 'PAYMENT_NOTIFICATION_INVALID', 'Notifikasi pembayaran tidak valid.');
  const eventKey = `${notification.orderId}:${rawNotification.transaction_status}:${rawNotification.status_code}:${rawNotification.gross_amount}:${rawNotification.settlement_time ?? rawNotification.transaction_time ?? ''}`;

  let result;
  try {
    result = await db.withTransaction(async (connection) => {
    const [eventRows] = await connection.execute(
      `INSERT INTO payment_provider_events
         (provider, event_key, provider_order_id, transaction_status, status_code,
          gross_amount, payment_type, payload)
       VALUES ('midtrans', $1, $2, $3, $4, $5, $6, $7::jsonb)
       ON CONFLICT (provider, event_key) DO NOTHING
       RETURNING id`,
      [eventKey, notification.orderId, rawNotification.transaction_status,
        rawNotification.status_code, notification.amount, notification.paymentType,
        JSON.stringify(rawNotification)]
    );
    if (eventRows.length === 0) {
      return { replayed: true, order_id: null, payment_status: notification.status };
    }
    const eventId = eventRows[0].id;
    const [[attempt]] = await connection.execute(
      `SELECT pa.id AS attempt_id, pa.status AS attempt_status, pa.order_id,
              p.id AS payment_id, p.status AS payment_status, p.provider_order_id,
              p.amount, o.status AS order_status, o.customer_id
         FROM payment_attempts pa
         JOIN payments p ON p.order_id = pa.order_id
         JOIN orders o ON o.id = pa.order_id
        WHERE pa.provider_order_id = $1
        FOR UPDATE OF pa, p`,
      [notification.orderId]
    );
    if (attempt) {
      if (!Number.isFinite(notification.amount) || Math.round(Number(attempt.amount)) !== Math.round(notification.amount)) {
        throw new AppError(422, 'PAYMENT_AMOUNT_MISMATCH', 'Nominal notifikasi pembayaran tidak cocok dengan tagihan.');
      }
      if (attempt.payment_status === 'REFUNDED' ||
          (attempt.payment_status === 'PAID' && !['REFUNDED', 'PARTIALLY_REFUNDED'].includes(notification.status)) ||
          (attempt.payment_status === 'PARTIALLY_REFUNDED' && notification.status !== 'REFUNDED')) {
      await connection.execute(`UPDATE payment_provider_events SET processing_status = 'REPLAYED', processed_at = NOW() WHERE id = $1`, [eventId]);
      return { replayed: true, order_id: attempt.order_id, payment_status: attempt.payment_status };
      }
      if (attempt.attempt_status !== 'PENDING' && notification.status === 'PENDING') {
        await connection.execute(`UPDATE payment_provider_events SET processing_status = 'REPLAYED', processed_at = NOW() WHERE id = $1`, [eventId]);
        return { replayed: true, order_id: attempt.order_id, payment_status: attempt.payment_status };
      }

      await connection.execute(
        `UPDATE payment_attempts SET status = $1, payment_type = COALESCE($2, payment_type),
                confirmed_at = CASE WHEN $1::varchar = 'PAID' THEN NOW() ELSE confirmed_at END
          WHERE id = $3`,
        [notification.status, notification.paymentType, attempt.attempt_id]
      );
      if (notification.status === 'PAID') {
        await connection.execute(
          `UPDATE payments SET status = 'PAID', payment_type = COALESCE($1, payment_type),
                  confirmed_at = NOW(), provider_order_id = $2, payment_url = NULL
            WHERE id = $3`,
          [notification.paymentType, notification.orderId, attempt.payment_id]
        );
        await connection.execute(
          `UPDATE orders SET payment_status = 'PAID' WHERE id = $1`,
          [attempt.order_id]
        );
        await capturePromoIfPaid(connection, attempt.order_id);
        await finalizeDriverEarning(connection, attempt.order_id);
        if (attempt.payment_status !== 'PAID') {
          await connection.execute(
            `INSERT INTO notifications (user_id, type, title, body, payload)
             VALUES ($1, 'PAYMENT_CONFIRMED', 'Pembayaran diterima',
                     'Pembayaran pesanan Anda berhasil.', $2::jsonb)`,
            [attempt.customer_id, JSON.stringify({ orderId: String(attempt.order_id) })]
          );
        } else {
          await connection.execute(
            `INSERT INTO notifications (user_id, type, title, body, payload)
             SELECT id, 'DUPLICATE_PAYMENT_REVIEW', 'Perlu tinjauan pembayaran',
                    'Ada lebih dari satu pembayaran digital berhasil untuk satu pesanan.', $1::jsonb
               FROM users WHERE role = 'admin' AND account_status = 'ACTIVE'`,
            [JSON.stringify({ orderId: String(attempt.order_id), providerOrderId: notification.orderId })]
          );
        }
      } else if (notification.status === 'REFUNDED') {
        await connection.execute(
          `UPDATE payments SET status = 'REFUNDED', payment_type = COALESCE($1, payment_type),
                  confirmed_at = NOW(), payment_url = NULL WHERE id = $2`,
          [notification.paymentType, attempt.payment_id]
        );
        await connection.execute(
          `UPDATE orders SET payment_status = 'REFUNDED' WHERE id = $1`, [attempt.order_id]
        );
        await reversePromoForFullRefund(connection, attempt.order_id, 'MIDTRANS_FULL_REFUND');
        await connection.execute(
          `INSERT INTO notifications (user_id, type, title, body, payload)
           VALUES ($1, 'PAYMENT_REFUNDED', 'Refund penuh tercatat',
                   'Server menerima notifikasi refund penuh untuk pesanan Anda.', $2::jsonb)`,
          [attempt.customer_id, JSON.stringify({ orderId: String(attempt.order_id) })]
        );
      } else if (attempt.provider_order_id === notification.orderId) {
        await connection.execute(
          `UPDATE payments SET status = $1, payment_type = COALESCE($2, payment_type), payment_url = NULL WHERE id = $3`,
          [notification.status, notification.paymentType, attempt.payment_id]
        );
        await connection.execute(
          `UPDATE orders SET payment_status = $1 WHERE id = $2`,
          [notification.status, attempt.order_id]
        );
      }
      await connection.execute(`UPDATE payment_provider_events SET processing_status = 'APPLIED', processed_at = NOW() WHERE id = $1`, [eventId]);
      return { replayed: false, order_id: attempt.order_id, payment_status: notification.status };
    }

    // Preserve webhook handling for transactions created before the attempt ledger existed.
    const [[legacyPayment]] = await connection.execute(
      `SELECT p.id, p.order_id, p.status, p.provider_order_id,
              o.status AS order_status, o.customer_id, p.amount
         FROM payments p JOIN orders o ON o.id = p.order_id
        WHERE p.provider_order_id = $1 FOR UPDATE OF p, o`,
      [notification.orderId]
    );
    if (!legacyPayment) throw new AppError(404, 'PAYMENT_NOT_FOUND', 'Referensi pembayaran tidak ditemukan.');
    if (!Number.isFinite(notification.amount) || Math.round(Number(legacyPayment.amount)) !== Math.round(notification.amount)) {
      throw new AppError(422, 'PAYMENT_AMOUNT_MISMATCH', 'Nominal notifikasi pembayaran tidak cocok dengan tagihan.');
    }
    if (legacyPayment.status === 'REFUNDED' ||
        (legacyPayment.status === 'PAID' && !['REFUNDED', 'PARTIALLY_REFUNDED'].includes(notification.status)) ||
        (legacyPayment.status === 'PARTIALLY_REFUNDED' && notification.status !== 'REFUNDED')) {
      return { replayed: true, order_id: legacyPayment.order_id, payment_status: legacyPayment.status };
    }
    await connection.execute(
      `UPDATE payments SET status = $1, payment_type = COALESCE($2, payment_type),
              confirmed_at = CASE WHEN $1::varchar = 'PAID' THEN NOW() ELSE confirmed_at END
        WHERE id = $3`,
      [notification.status, notification.paymentType, legacyPayment.id]
    );
    await connection.execute(
      `UPDATE orders SET payment_status = $1,
             status = CASE WHEN $1 = 'PAID' AND status = 'AWAITING_PAYMENT' THEN 'CREATED' ELSE status END,
             version = version + CASE WHEN $1 = 'PAID' AND status = 'AWAITING_PAYMENT' THEN 1 ELSE 0 END
        WHERE id = $2`,
      [notification.status, legacyPayment.order_id]
    );
    if (notification.status === 'REFUNDED') {
      await reversePromoForFullRefund(connection, legacyPayment.order_id, 'MIDTRANS_FULL_REFUND');
      await connection.execute(
        `INSERT INTO notifications (user_id, type, title, body, payload)
         VALUES ($1, 'PAYMENT_REFUNDED', 'Refund penuh tercatat',
                 'Server menerima notifikasi refund penuh untuk pesanan Anda.', $2::jsonb)`,
        [legacyPayment.customer_id, JSON.stringify({ orderId: String(legacyPayment.order_id) })]
      );
    }
    if (notification.status === 'PAID') {
      await finalizeDriverEarning(connection, legacyPayment.order_id);
    }
    if (notification.status === 'PAID' && legacyPayment.order_status === 'AWAITING_PAYMENT') {
      await connection.execute(
        `INSERT INTO order_status_history (order_id, from_status, to_status, actor_role)
         VALUES ($1, 'AWAITING_PAYMENT', 'CREATED', 'system')`,
        [legacyPayment.order_id]
      );
      await connection.execute(
        `INSERT INTO notifications (user_id, type, title, body, payload)
         VALUES ($1, 'PAYMENT_CONFIRMED', 'Pembayaran diterima',
                 'Pembayaran pesanan Anda berhasil.', $2::jsonb)`,
        [legacyPayment.customer_id, JSON.stringify({ orderId: String(legacyPayment.order_id) })]
      );
    }
    await connection.execute(`UPDATE payment_provider_events SET processing_status = 'APPLIED', processed_at = NOW() WHERE id = $1`, [eventId]);
    return { replayed: false, order_id: legacyPayment.order_id, payment_status: notification.status };
    });
  } catch (error) {
    await db.query(
      `INSERT INTO payment_provider_events
         (provider, event_key, provider_order_id, transaction_status, status_code,
          gross_amount, payment_type, payload, processing_status, processed_at)
       VALUES ('midtrans', $1, $2, $3, $4, $5, $6, $7::jsonb, 'REJECTED', NOW())
       ON CONFLICT (provider, event_key) DO NOTHING`,
      [eventKey, notification.orderId, rawNotification.transaction_status,
        rawNotification.status_code, notification.amount, notification.paymentType,
        JSON.stringify(rawNotification)]
    );
    throw error;
  }
  return { data: { received: true, orderId: String(result.order_id), paymentStatus: notification.status, replayed: result.replayed } };
}

export async function listPaymentProviderEvents({ db, req }) {
  const page = Math.max(1, Number(req.validated?.query?.page ?? 1));
  const limit = Math.min(100, Math.max(1, Number(req.validated?.query?.limit ?? 20)));
  const status = req.validated?.query?.status;
  const values = [];
  let filter = "provider = 'midtrans'";
  if (status) {
    values.push(status);
    filter += ` AND processing_status = $${values.length}`;
  }
  const countResult = await db.query(
    `SELECT COUNT(*)::int AS total FROM payment_provider_events WHERE ${filter}`,
    values
  );
  values.push(limit, (page - 1) * limit);
  const rowsResult = await db.query(
    `SELECT id, event_key, provider_order_id, transaction_status, status_code,
            gross_amount, payment_type, processing_status, received_at, processed_at
       FROM payment_provider_events WHERE ${filter}
      ORDER BY received_at DESC, id DESC LIMIT $${values.length - 1} OFFSET $${values.length}`,
    values
  );
  return {
    data: rowsResult[0].map((row) => ({
      id: String(row.id), eventKey: row.event_key, providerOrderId: row.provider_order_id,
      transactionStatus: row.transaction_status, statusCode: row.status_code,
      amount: Number(row.gross_amount), paymentType: row.payment_type,
      processingStatus: row.processing_status, receivedAt: row.received_at,
      processedAt: row.processed_at,
    })),
    meta: { page, limit, total: Number(countResult[0][0]?.total ?? 0) },
  };
}

export async function startLocalMockPayment({ db, req }) {
  const config = req.app?.locals?.config;
  const maxAttempts = assertLocalPaymentMockReady(config);
  const method = String(req.body?.method ?? PAYMENT_METHODS.QRIS).toUpperCase();
  if (!LOCAL_MOCK_PAYMENT_METHODS.includes(method)) {
    throw new AppError(422, 'PAYMENT_METHOD_NOT_SUPPORTED', 'Metode pembayaran mock hanya mendukung QRIS dan E-Wallet.');
  }
  const userId = await getUserId(db, req.auth);
  const prepared = await db.withTransaction(async (connection) => {
    const [[order]] = await connection.execute(
      `SELECT o.id, o.public_id, o.customer_id, o.service_code, o.status AS order_status,
              p.id AS payment_id, p.method, p.status AS payment_status, p.amount
         FROM orders o JOIN payments p ON p.order_id = o.id
        WHERE o.id = $1 FOR UPDATE OF o, p`,
      [req.params.id]
    );
    if (!order) throw new AppError(404, 'ORDER_NOT_FOUND', 'Pesanan tidak ditemukan.');
    if (String(order.customer_id) !== String(userId)) throw new AppError(403, 'FORBIDDEN', 'Pesanan ini bukan milik Anda.');
    assertServiceReleased(config, order.service_code, 'Pembayaran digital');
    if (!['COMPLETED', 'DELIVERED'].includes(order.order_status)) {
      throw new AppError(409, 'PAYMENT_NOT_PAYABLE', 'Pembayaran digital tersedia setelah layanan selesai.');
    }
    if (order.payment_status === 'PAID') {
      return { paid: true, orderId: order.id, orderStatus: order.order_status, method: order.method };
    }
    if (order.method === PAYMENT_METHODS.MIDTRANS) {
      throw new AppError(409, 'PAYMENT_METHOD_NOT_DIGITAL', 'Pesanan ini memakai gateway Midtrans. Gunakan tautan pembayaran yang sudah dibuat.');
    }
    if (![PAYMENT_METHODS.CASH, ...LOCAL_MOCK_PAYMENT_METHODS].includes(order.method)) {
      throw new AppError(409, 'PAYMENT_METHOD_NOT_SUPPORTED', 'Metode pembayaran pesanan tidak didukung.');
    }

    const [[latestAttempt]] = await connection.execute(
      `SELECT id, attempt_number, status, expires_at
         FROM payment_attempts WHERE order_id = $1
        ORDER BY attempt_number DESC LIMIT 1 FOR UPDATE`,
      [order.id]
    );
    if (latestAttempt?.status === 'PENDING' && latestAttempt.expires_at &&
        new Date(latestAttempt.expires_at).getTime() <= Date.now()) {
      await connection.execute(
        `UPDATE payment_attempts SET status = 'EXPIRED' WHERE id = $1 AND status = 'PENDING'`,
        [latestAttempt.id]
      );
      await connection.execute(
        `UPDATE payments SET status = 'EXPIRED', payment_url = NULL WHERE id = $1`,
        [order.payment_id]
      );
      await connection.execute(`UPDATE orders SET payment_status = 'EXPIRED' WHERE id = $1`, [order.id]);
      latestAttempt.status = 'EXPIRED';
    }
    if (latestAttempt?.status === 'PENDING') {
      return {
        reused: true, orderId: order.id, orderStatus: order.order_status,
        paymentStatus: order.payment_status, method: order.method,
        attemptNumber: latestAttempt.attempt_number, expiresAt: latestAttempt.expires_at,
      };
    }
    if (latestAttempt && !['FAILED', 'EXPIRED', 'CANCELLED'].includes(latestAttempt.status)) {
      throw new AppError(409, 'PAYMENT_NOT_RETRYABLE', 'Status percobaan pembayaran belum memungkinkan percobaan baru.');
    }
    const [[attemptCount]] = await connection.execute(
      'SELECT COUNT(*) AS total FROM payment_attempts WHERE order_id = $1',
      [order.id]
    );
    const attemptNumber = Number(attemptCount.total) + 1;
    if (attemptNumber > maxAttempts) {
      throw new AppError(409, 'PAYMENT_ATTEMPTS_EXHAUSTED', 'Batas percobaan pembayaran tercapai. Gunakan fallback Tunai atau hubungi Bantuan.');
    }
    const providerOrderId = `${order.public_id}-MOCK-P${attemptNumber}-${randomUUID().slice(0, 8)}`;
    const expiresAt = new Date(Date.now() + 5 * 60 * 1000);
    await connection.execute(
      `INSERT INTO payment_attempts
         (order_id, attempt_number, provider_order_id, status, payment_type, expires_at)
       VALUES ($1, $2, $3, 'PENDING', $4, $5)`,
      [order.id, attemptNumber, providerOrderId, method, expiresAt]
    );
    await connection.execute(
      `UPDATE payments SET method = $1, payment_type = $1, status = 'PENDING',
              provider_order_id = $2, payment_url = NULL, confirmed_at = NULL
        WHERE id = $3`,
      [method, providerOrderId, order.payment_id]
    );
    await connection.execute(`UPDATE orders SET payment_status = 'PENDING' WHERE id = $1`, [order.id]);
    return {
      orderId: order.id, publicId: order.public_id, orderStatus: order.order_status,
      paymentId: order.payment_id, method, amount: Math.round(Number(order.amount)),
      providerOrderId, attemptNumber, expiresAt,
    };
  });
  return {
    data: {
      orderId: String(prepared.orderId),
      method: prepared.method,
      status: prepared.paid ? 'PAID' : 'PENDING',
      isLocalMock: true,
      ...(prepared.attemptNumber ? { attemptNumber: prepared.attemptNumber, expiresAt: prepared.expiresAt } : {}),
    },
    meta: { reused: Boolean(prepared.reused), provider: 'local_mock' },
  };
}

export async function setLocalMockPaymentResult({ db, req }) {
  const config = req.app?.locals?.config;
  const maxAttempts = assertLocalPaymentMockReady(config);
  const status = String(req.body?.status ?? '').toUpperCase();
  if (!LOCAL_MOCK_PAYMENT_RESULTS.includes(status)) {
    throw new AppError(422, 'PAYMENT_RESULT_INVALID', 'Hasil mock harus PAID, PENDING, FAILED, EXPIRED, CANCELLED, atau REFUNDED.');
  }
  const userId = await getUserId(db, req.auth);
  const result = await db.withTransaction(async (connection) => {
    const [[row]] = await connection.execute(
      `SELECT o.id AS order_id, o.customer_id, o.service_code, o.status AS order_status,
              p.id AS payment_id, p.method, p.status AS payment_status
         FROM orders o JOIN payments p ON p.order_id = o.id
        WHERE o.id = $1 FOR UPDATE OF o, p`,
      [req.params.id]
    );
    if (!row) throw new AppError(404, 'ORDER_NOT_FOUND', 'Pesanan tidak ditemukan.');
    if (String(row.customer_id) !== String(userId)) throw new AppError(403, 'FORBIDDEN', 'Pesanan ini bukan milik Anda.');
    assertServiceReleased(config, row.service_code, 'Pembayaran digital');
    if (!LOCAL_MOCK_PAYMENT_METHODS.includes(row.method)) {
      throw new AppError(409, 'PAYMENT_METHOD_NOT_LOCAL_MOCK', 'Pesanan ini tidak menggunakan pembayaran mock lokal.');
    }
    const [[attempt]] = await connection.execute(
      `SELECT id, status, expires_at FROM payment_attempts
        WHERE order_id = $1 ORDER BY attempt_number DESC LIMIT 1 FOR UPDATE`,
      [row.order_id]
    );
    if (status === 'REFUNDED') {
      if (row.payment_status !== 'PAID' || attempt?.status !== 'PAID') {
        throw new AppError(409, 'PAYMENT_NOT_REFUNDABLE', 'Refund mock hanya tersedia setelah pembayaran lunas.');
      }
      await connection.execute(`UPDATE payment_attempts SET status = 'REFUNDED' WHERE id = $1`, [attempt.id]);
      await connection.execute(
        `UPDATE payments SET status = 'REFUNDED', confirmed_at = NOW(), payment_url = NULL WHERE id = $1`,
        [row.payment_id]
      );
      await connection.execute(`UPDATE orders SET payment_status = 'REFUNDED' WHERE id = $1`, [row.order_id]);
      await reversePromoForFullRefund(connection, row.order_id, 'LOCAL_MOCK_FULL_REFUND');
      await connection.execute(
        `INSERT INTO notifications (user_id, type, title, body, payload)
         VALUES ($1, 'PAYMENT_REFUNDED', 'Refund mock tercatat',
                 'Pembayaran simulasi ditandai dikembalikan pada pesanan Anda.', $2::jsonb)`,
        [row.customer_id, JSON.stringify({ orderId: String(row.order_id) })]
      );
      return { orderId: row.order_id, status: 'REFUNDED' };
    }
    if (!attempt || attempt.status !== 'PENDING') {
      throw new AppError(409, 'PAYMENT_ATTEMPT_NOT_PENDING', 'Mulai percobaan QRIS atau E-Wallet mock terlebih dahulu.');
    }
    if (status === 'PAID' && attempt.expires_at && new Date(attempt.expires_at).getTime() <= Date.now()) {
      await connection.execute(
        `UPDATE payment_attempts SET status = 'EXPIRED' WHERE id = $1 AND status = 'PENDING'`,
        [attempt.id]
      );
      await connection.execute(`UPDATE payments SET status = 'EXPIRED', payment_url = NULL WHERE id = $1`, [row.payment_id]);
      await connection.execute(`UPDATE orders SET payment_status = 'EXPIRED' WHERE id = $1`, [row.order_id]);
      throw new AppError(409, 'PAYMENT_ATTEMPT_EXPIRED', 'Percobaan pembayaran sudah kedaluwarsa. Mulai percobaan baru.');
    }
    if (status === 'PENDING') {
      return { orderId: row.order_id, status: 'PENDING', replayed: true };
    }
    if (status === 'PAID') {
      await connection.execute(
        `UPDATE payment_attempts SET status = 'PAID', confirmed_at = NOW() WHERE id = $1`,
        [attempt.id]
      );
      await connection.execute(
        `UPDATE payments SET status = 'PAID', confirmed_at = NOW(), payment_url = NULL WHERE id = $1`,
        [row.payment_id]
      );
      await connection.execute(`UPDATE orders SET payment_status = 'PAID' WHERE id = $1`, [row.order_id]);
      await capturePromoIfPaid(connection, row.order_id);
      await finalizeDriverEarning(connection, row.order_id);
      await connection.execute(
        `INSERT INTO notifications (user_id, type, title, body, payload)
         VALUES ($1, 'PAYMENT_CONFIRMED', 'Pembayaran diterima',
                 'Pembayaran simulasi pesanan Anda berhasil.', $2::jsonb)`,
        [row.customer_id, JSON.stringify({ orderId: String(row.order_id) })]
      );
      return { orderId: row.order_id, status: 'PAID' };
    }
    await connection.execute(`UPDATE payment_attempts SET status = $1 WHERE id = $2`, [status, attempt.id]);
    await connection.execute(
      `UPDATE payments SET status = $1, payment_url = NULL, confirmed_at = NULL WHERE id = $2`,
      [status, row.payment_id]
    );
    await connection.execute(`UPDATE orders SET payment_status = $1 WHERE id = $2`, [status, row.order_id]);
    return { orderId: row.order_id, status };
  });
  return {
    data: {
      orderId: String(result.orderId),
      status: result.status,
      isLocalMock: true,
      maxAttempts,
    },
    meta: { provider: 'local_mock', replayed: Boolean(result.replayed) },
  };
}

export async function chooseCashFallback({ db, req }) {
  const customerId = await getUserId(db, req.auth);
  const result = await db.withTransaction(async (connection) => {
    const [[payment]] = await connection.execute(
      `SELECT o.id AS order_id, o.customer_id, o.status AS order_status,
              p.id AS payment_id, p.method, p.status AS payment_status
         FROM orders o JOIN payments p ON p.order_id = o.id
        WHERE o.id = $1 FOR UPDATE OF o, p`,
      [req.params.id]
    );
    if (!payment) throw new AppError(404, 'ORDER_NOT_FOUND', 'Pesanan tidak ditemukan.');
    if (String(payment.customer_id) !== String(customerId)) throw new AppError(403, 'FORBIDDEN', 'Pesanan ini bukan milik Anda.');
    if (!['COMPLETED', 'DELIVERED'].includes(payment.order_status)) {
      throw new AppError(409, 'PAYMENT_NOT_PAYABLE', 'Fallback Tunai tersedia setelah layanan selesai.');
    }
    if (payment.method === PAYMENT_METHODS.CASH && payment.payment_status === 'PENDING') {
      return { orderId: payment.order_id, replayed: true };
    }
    const digitalMethods = [PAYMENT_METHODS.MIDTRANS, ...LOCAL_MOCK_PAYMENT_METHODS];
    if (!digitalMethods.includes(payment.method) || !['FAILED', 'EXPIRED', 'CANCELLED'].includes(payment.payment_status)) {
      throw new AppError(409, 'CASH_FALLBACK_NOT_AVAILABLE', 'Fallback Tunai tersedia setelah percobaan digital gagal, kedaluwarsa, atau dibatalkan.');
    }
    await connection.execute(
      `UPDATE payments SET method = $1, payment_type = NULL, status = 'PENDING',
              provider_order_id = NULL, payment_url = NULL, confirmed_at = NULL
        WHERE id = $2`,
      [PAYMENT_METHODS.CASH, payment.payment_id]
    );
    await connection.execute(
      `UPDATE orders SET payment_status = 'PENDING' WHERE id = $1`,
      [payment.order_id]
    );
    return { orderId: payment.order_id, replayed: false };
  });
  return { data: { orderId: String(result.orderId), paymentMethod: PAYMENT_METHODS.CASH, paymentStatus: 'PENDING' }, meta: { replayed: result.replayed } };
}
