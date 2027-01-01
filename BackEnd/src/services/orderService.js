import { randomUUID } from 'node:crypto';
import { AppError } from '../middlewares/errorHandler.js';
import { signHs256Jwt, verifyHs256Jwt } from '../utils/jwt.js';
import { ACTIVE_TARIFFS, calculateFare } from '../config/tariff.js';
import { LOCAL_MOCK_PAYMENT_METHODS, PAYMENT_METHODS } from '../config/constants.js';
import { getDriverRecord, getUserId } from './identity.js';
import { getRouteDistanceMeters } from './osrmRouteService.js';
import { isMidtransRuntimeReady } from '../integrations/payments/midtrans.js';
import { capturePromoIfPaid, quotePromo, reservePromo, updatePromoRedemption } from './promoService.js';
import { markOrderNoDriver } from './orderLifecycleService.js';
import { finalizeDriverEarning } from './earningsService.js';

const TRIP_EVENT_STATUS = Object.freeze({
  START_PICKUP: 'DRIVER_EN_ROUTE',
  DRIVER_ARRIVED: 'DRIVER_ARRIVED',
  START_TRIP: 'IN_TRIP',
  COMPLETE_TRIP: 'COMPLETED',
});
const VEHICLE_SERVICE = Object.freeze({ MOTOR: 'OJEK', MOBIL: 'MOBIL' });

export function isLocalSimulationEnabled(config) {
  return !config?.isProduction && Boolean(config?.runtime?.allowLocalPaymentMock);
}

function isServiceReleased(config, serviceCode) {
  if (['OJEK', 'MOBIL'].includes(serviceCode)) {
    return Boolean(config?.runtime?.allowRideCheckout && config?.integrations?.mapProvider === 'osrm' && config?.integrations?.mapRoutingBaseUrl);
  }
  if (['FOOD', 'DELIVERY'].includes(serviceCode)) {
    const simulationReady = isLocalSimulationEnabled(config) && config?.runtime?.allowFoodDeliveryCheckout;
    const pilotReady = config?.runtime?.allowCr001PilotActivation && config?.runtime?.allowFoodDeliveryCheckout && isMidtransRuntimeReady(config);
    return Boolean((simulationReady || pilotReady) && config?.integrations?.mapProvider === 'osrm' && config?.integrations?.mapRoutingBaseUrl);
  }
  return false;
}

export function assertServiceReleased(config, serviceCode, featureName) {
  if (isServiceReleased(config, serviceCode)) return;
  throw new AppError(501, 'SERVICE_RELEASE_NOT_CONFIGURED', `${featureName} belum dibuka untuk layanan ini.`, [{ serviceCode, active: false }]);
}

function assertLocalService(config, serviceCode) {
  if (['OJEK', 'MOBIL'].includes(serviceCode)) {
    if (isServiceReleased(config, serviceCode)) return;
    throw new AppError(
      422,
      'SERVICE_RELEASE_NOT_CONFIGURED',
      'Layanan ini belum ditetapkan fase rilisnya dan tidak menerima pesanan baru.',
      [{ gateIds: ['CR001-TBD-10'], active: false }]
    );
  }
}

async function resolveService(db, serviceId) {
  const [rows] = await db.query(
    'SELECT id, code, name FROM services WHERE id = $1 LIMIT 1',
    [serviceId]
  );
  if (!rows[0]) throw new AppError(422, 'SERVICE_NOT_FOUND', 'Layanan tidak ditemukan.');
  return rows[0];
}

async function notify(db, userId, type, title, body, payload = null) {
  await db.query(
    `INSERT INTO notifications (user_id, type, title, body, payload)
     VALUES ($1, $2, $3, $4, $5)`,
    [userId, type, title, body, payload ? JSON.stringify(payload) : null]
  );
}

function serializeOrder(row) {
  return {
    id: String(row.id),
    publicId: row.public_id,
    serviceCode: row.service_code,
    status: row.status,
    version: row.version,
    paymentStatus: row.payment_status,
    driverId: row.driver_id ? String(row.driver_id) : null,
    pickup: { latitude: row.pickup_lat, longitude: row.pickup_lng },
    dropoff: { latitude: row.dropoff_lat, longitude: row.dropoff_lng },
    fareSnapshot: row.fare_snapshot,
    serviceDetails: row.service_details ?? null,
    note: row.note,
    createdAt: row.created_at,
    updatedAt: row.updated_at,
  };
}

export async function listServices({ db, req }) {
  const config = req.app?.locals?.config;
  const rideCheckoutEnabled = Boolean(
    config?.runtime?.allowRideCheckout &&
    config?.integrations?.mapProvider === 'osrm' &&
    config?.integrations?.mapRoutingBaseUrl
  );
  const routeConfigured = Boolean(
    config?.integrations?.mapProvider === 'osrm' &&
    config?.integrations?.mapRoutingBaseUrl
  );
  const checkoutEnabled = Boolean(
    config?.runtime?.allowFoodDeliveryCheckout && routeConfigured &&
    (isLocalSimulationEnabled(config) || (config?.runtime?.allowCr001PilotActivation && isMidtransRuntimeReady(config)))
  );
  const [rows] = await db.query('SELECT id, code, name, is_available_for_new_orders FROM services ORDER BY id');
  return {
    data: rows.map((row) => {
      const isRideService = ['OJEK', 'MOBIL'].includes(row.code);
      const isFoodService = ['FOOD', 'DELIVERY'].includes(row.code);
      const tariff = ACTIVE_TARIFFS[row.code] ?? (isFoodService ? ACTIVE_TARIFFS.OJEK : null);
      const isAvailable =
        (rideCheckoutEnabled && isRideService) ||
        (checkoutEnabled && isFoodService);
      const unavailableReason = isAvailable
        ? null
        : isRideService
          ? !config?.runtime?.allowRideCheckout
            ? 'Pemesanan Ojek/Mobil belum diaktifkan di backend.'
            : !routeConfigured
              ? 'Endpoint OSRM belum dikonfigurasi di backend.'
              : 'Persyaratan pemesanan belum terpenuhi.'
          : !isLocalSimulationEnabled(config) && !config?.runtime?.allowCr001PilotActivation
            ? 'Pilot Makanan/Kirim belum diaktifkan; checklist operasional masih berlaku.'
            : !config?.runtime?.allowFoodDeliveryCheckout
              ? 'Checkout Makanan/Kirim belum dibuka untuk pilot.'
              : !routeConfigured
                ? 'Endpoint OSRM belum dikonfigurasi di backend.'
                : !isMidtransRuntimeReady(config)
                  ? 'Gateway pembayaran belum dikonfigurasi.'
                  : 'Persyaratan checkout belum terpenuhi.';
      return {
        serviceId: String(row.id),
        code: row.code,
        name: row.name,
        isAvailableForNewOrders: isAvailable,
        releasePhaseConfigured: isAvailable,
        unavailableReason,
        tariff,
        tariffNote: row.code === 'OJEK'
          ? `Termasuk ${tariff.includedDistanceKm} km pertama; jarak berikutnya Rp${tariff.perKmFare.toLocaleString('id-ID')}/km. Dibulatkan ke atas Rp${tariff.roundingIncrement.toLocaleString('id-ID')}.`
          : row.code === 'MOBIL'
            ? `Termasuk ${tariff.includedDistanceKm} km pertama; jarak berikutnya Rp${tariff.perKmFare.toLocaleString('id-ID')}/km. Dibulatkan ke atas Rp${tariff.roundingIncrement.toLocaleString('id-ID')}.`
            : row.code === 'FOOD'
              ? 'Ongkir mengikuti tarif Ojek; harga menu dihitung terpisah.'
              : row.code === 'DELIVERY'
                ? 'Tarif Kirim mengikuti tarif Ojek.'
                : null,
      };
    }),
  };
}

export async function createEstimate({ db, req }) {
  const config = req.app?.locals?.config;
  const service = await resolveService(db, req.body.serviceId);
  assertLocalService(config, service.code);
  const route = await getRouteDistanceMeters({
    config,
    serviceCode: service.code,
    pickup: req.body.pickup,
    dropoff: req.body.dropoff,
  });
  const fare = calculateFare(service.code, route.distanceMeters / 1000);
  const fareSnapshot = {
    ...fare,
    encodedPolyline: route.encodedPolyline,
    routeProvider: route.routeProvider,
  };
  const userId = String(await getUserId(db, req.auth));
  const promo = req.body.promoCode
    ? await quotePromo({
        db,
        code: req.body.promoCode,
        userId,
        serviceCode: service.code,
        eligibleAmount: fare.totalFare,
        totalAmount: fare.totalFare,
      })
    : null;
  if (promo) {
    fareSnapshot.promoCode = promo.code;
    fareSnapshot.promoDiscount = promo.discountAmount;
    fareSnapshot.payableTotal = fare.totalFare - promo.discountAmount;
  }
  const estimateRef = signHs256Jwt(
    {
      typ: 'order_estimate',
      sub: userId,
      serviceId: String(service.id),
      serviceCode: service.code,
      pickup: req.body.pickup,
      dropoff: req.body.dropoff,
      fare: fareSnapshot,
      promo,
    },
    config.auth.accessSecret,
    { expiresInSeconds: 300, issuer: config.auth.issuer || undefined }
  );
  return {
    data: {
      estimateRef,
      serviceCode: service.code,
      distanceMeters: route.distanceMeters,
      fare: fare.totalFare,
      payableTotal: fareSnapshot.payableTotal ?? fare.totalFare,
      promo: promo ? { code: promo.code, discountAmount: promo.discountAmount } : null,
      breakdown: fareSnapshot,
      isFinal: true,
      expiresInSeconds: 300,
    },
    meta: { tariffVersion: fare.tariffVersion, routeProvider: route.routeProvider },
  };
}

export async function createOrder({ db, req }) {
  const config = req.app?.locals?.config;
  const service = await resolveService(db, req.body.serviceId);
  assertLocalService(config, service.code);
  const verified = verifyHs256Jwt(req.body.estimateRef, config.auth.accessSecret, {
    issuer: config.auth.issuer || undefined,
  });
  const estimate = verified.valid ? verified.payload : null;
  const samePoint = (a, b) =>
    a && b && Math.abs(Number(a.lat) - Number(b.lat)) < 1e-6 &&
    Math.abs(Number(a.lng) - Number(b.lng)) < 1e-6;
  if (
    !estimate ||
    estimate.typ !== 'order_estimate' ||
    estimate.sub !== String(await getUserId(db, req.auth)) ||
    estimate.serviceId !== String(service.id) ||
    estimate.serviceCode !== service.code ||
    !samePoint(estimate.pickup, req.body.pickup) ||
    !samePoint(estimate.dropoff, req.body.dropoff) ||
    !estimate.fare ||
    !Number.isSafeInteger(estimate.fare.totalFare) ||
    !Number.isSafeInteger(estimate.fare.payableTotal ?? estimate.fare.totalFare)
  ) {
    throw new AppError(422, 'ESTIMATE_INVALID_OR_EXPIRED', 'Minta estimasi baru sebelum membuat pesanan.');
  }

  const customerId = await getUserId(db, req.auth);
  const result = await db.withTransaction(async (connection) => {
    const [[existing]] = await connection.execute(
      'SELECT id, public_id, customer_id, status, version, fare_snapshot FROM orders WHERE idempotency_key = $1 LIMIT 1',
      [req.idempotencyKey]
    );
    if (existing) {
      if (String(existing.customer_id) !== String(customerId)) {
        throw new AppError(409, 'IDEMPOTENCY_KEY_REUSED', 'Kunci pesanan sudah digunakan. Silakan coba lagi.');
      }
      return { ...existing, replayed: true };
    }

    const publicId = `ORD-${randomUUID().slice(0, 8).toUpperCase()}`;
    const [[order]] = await connection.execute(
      `INSERT INTO orders
         (public_id, customer_id, service_code, pickup_lat, pickup_lng, dropoff_lat,
          dropoff_lng, status, fare_snapshot, note, idempotency_key)
       VALUES ($1, $2, $3, $4, $5, $6, $7, 'CREATED', $8::jsonb, $9, $10)
       RETURNING id, public_id, status, version, fare_snapshot`,
      [
        publicId,
        customerId,
        service.code,
        req.body.pickup.lat,
        req.body.pickup.lng,
        req.body.dropoff.lat,
        req.body.dropoff.lng,
        JSON.stringify(estimate.fare),
        req.body.note ?? null,
        req.idempotencyKey,
      ]
    );
    if (estimate.promo) {
      const reserved = await reservePromo(connection, {
        code: estimate.promo.code,
        userId: customerId,
        orderId: order.id,
        serviceCode: service.code,
        eligibleAmount: estimate.fare.totalFare,
        totalAmount: estimate.fare.totalFare,
        expectedPromo: estimate.promo,
      });
      if (reserved.discountAmount !== estimate.fare.promoDiscount) {
        throw new AppError(422, 'PROMO_QUOTE_CHANGED', 'Aturan atau kuota Promo berubah. Minta estimasi baru.');
      }
    }
    const requestedMethod = String(req.body.paymentMethod ?? PAYMENT_METHODS.CASH).toUpperCase();
    const midtransAllowed = ['OJEK', 'MOBIL'].includes(service.code) &&
      config?.runtime?.allowRideCheckout && isMidtransRuntimeReady(config);
    const paymentMethod = ([PAYMENT_METHODS.CASH, ...LOCAL_MOCK_PAYMENT_METHODS].includes(requestedMethod) ||
      (requestedMethod === PAYMENT_METHODS.MIDTRANS && midtransAllowed))
      ? requestedMethod
      : PAYMENT_METHODS.CASH;
    await connection.execute(
      `INSERT INTO payments (order_id, method, payment_type, status, amount)
       VALUES ($1, $2, $3, 'PENDING', $4)`,
      [
        order.id,
        paymentMethod,
        LOCAL_MOCK_PAYMENT_METHODS.includes(paymentMethod) ? paymentMethod : null,
        estimate.fare.payableTotal ?? estimate.fare.totalFare,
      ]
    );
    await connection.execute(
      `INSERT INTO order_status_history (order_id, from_status, to_status, actor_role)
       VALUES ($1, NULL, 'CREATED', 'customer')`,
      [order.id]
    );
    await connection.execute(
      `INSERT INTO notifications (user_id, type, title, body, payload)
       VALUES ($1, 'ORDER_CREATED', 'Pesanan dibuat',
               'Pesanan Anda dibuat dan sedang menunggu Driver.', $2::jsonb)`,
      [customerId, JSON.stringify({ orderId: String(order.id) })]
    );
    return { ...order, replayed: false };
  });
  return {
    data: {
      id: String(result.id),
      publicId: result.public_id,
      status: result.status,
      version: result.version,
      fareSnapshot: result.fare_snapshot,
    },
    meta: { replayed: result.replayed },
  };
}

export async function listOffers({ db, req }) {
  const driver = await getDriverRecord(db, req.auth);
  if (driver.availability_status !== 'ONLINE') {
    throw new AppError(403, 'DRIVER_OFFLINE', 'Driver harus ONLINE untuk melihat tawaran.');
  }
  const [vehicles] = await db.query(
    'SELECT vehicle_type FROM vehicles WHERE driver_id = $1',
    [driver.id]
  );
  const serviceCodes = [
    ...new Set(vehicles.map((vehicle) => VEHICLE_SERVICE[vehicle.vehicle_type]).filter(Boolean)),
  ];
  const config = req.app?.locals?.config;
  if (
    vehicles.some((vehicle) => vehicle.vehicle_type === 'MOTOR') &&
    config?.runtime?.allowFoodDeliveryCheckout &&
    (isLocalSimulationEnabled(config) || config?.runtime?.allowCr001PilotActivation)
  ) serviceCodes.push('FOOD', 'DELIVERY');
  const eligibleServiceCodes = [...new Set(serviceCodes)];
  if (eligibleServiceCodes.length === 0) return { data: [] };

  await db.query(
    `UPDATE order_offers SET status = 'EXPIRED', responded_at = NOW()
      WHERE status = 'OFFERED' AND offered_at <= NOW() - INTERVAL '30 seconds'`
  );

  // $1 = driver.id (awal), $2..$N = serviceCodes, $N+1 = driver.id (akhir)
  const scPlaceholders = eligibleServiceCodes.map((_, i) => `$${i + 2}`).join(',');
  const lastParam = eligibleServiceCodes.length + 2;
  await db.query(
    `INSERT INTO order_offers (order_id, driver_id, status)
     SELECT o.id, $1, 'OFFERED'
       FROM orders o
      WHERE o.status IN ('CREATED', 'READY_FOR_PICKUP') AND o.driver_id IS NULL
        AND o.service_code IN (${scPlaceholders})
        AND (
          o.service_code NOT IN ('FOOD', 'DELIVERY')
          OR EXISTS (
            SELECT 1 FROM vehicles eligible_vehicle
             WHERE eligible_vehicle.driver_id = $1
               AND eligible_vehicle.vehicle_type = 'MOTOR'
          )
        )
        AND (o.service_code <> 'FOOD' OR o.status = 'READY_FOR_PICKUP')
        AND (o.service_code <> 'DELIVERY' OR o.status = 'CREATED')
        AND NOT EXISTS (
          SELECT 1 FROM order_offers oo
           WHERE oo.order_id = o.id AND oo.driver_id = $${lastParam}
        )
     ON CONFLICT DO NOTHING`,
    [driver.id, ...eligibleServiceCodes, driver.id]
  );

  const [rows] = await db.query(
    `SELECT oo.id AS offer_id, o.id, o.public_id, o.service_code, o.pickup_lat, o.pickup_lng,
            o.dropoff_lat, o.dropoff_lng, o.note, o.fare_snapshot, o.service_details, o.created_at,
            u.name AS customer_name
       FROM order_offers oo
       JOIN orders o ON o.id = oo.order_id
       JOIN users u ON u.id = o.customer_id
      WHERE oo.driver_id = $1 AND oo.status = 'OFFERED'
        AND o.service_code = ANY($2::text[])
        AND o.status IN ('CREATED', 'READY_FOR_PICKUP') AND o.driver_id IS NULL
        AND (o.service_code <> 'FOOD' OR o.status = 'READY_FOR_PICKUP')
        AND (o.service_code <> 'DELIVERY' OR o.status = 'CREATED')
      ORDER BY o.created_at, o.id`,
    [driver.id, eligibleServiceCodes]
  );

  return {
    data: rows.map((row) => ({
      offerId: String(row.offer_id),
      orderId: String(row.id),
      publicId: row.public_id,
      serviceCode: row.service_code,
      customerName: row.customer_name ?? 'Pelanggan',
      note: row.note ?? null,
      fareSnapshot: row.fare_snapshot,
      serviceDetails: row.service_details ?? null,
      pickup: { latitude: row.pickup_lat, longitude: row.pickup_lng },
      dropoff: { latitude: row.dropoff_lat, longitude: row.dropoff_lng },
      createdAt: row.created_at,
      fare: null,
    })),
    meta: { farePending: true },
  };
}

export async function acceptOffer({ db, req }) {
  const driver = await getDriverRecord(db, req.auth);
  const config = req.app?.locals?.config;
  const result = await db.withTransaction(async (connection) => {
    const [[offer]] = await connection.execute(
      'SELECT id, order_id, driver_id, status, offered_at FROM order_offers WHERE id = $1 FOR UPDATE',
      [req.body.offerId]
    );
    if (!offer || String(offer.driver_id) !== String(driver.id) || offer.status !== 'OFFERED') {
      throw new AppError(409, 'OFFER_UNAVAILABLE', 'Tawaran tidak tersedia untuk driver ini.');
    }
    if (Date.now() - new Date(offer.offered_at).getTime() >= 30_000) {
      await connection.execute(
        `UPDATE order_offers SET status = 'EXPIRED', responded_at = NOW() WHERE id = $1`, [offer.id]
      );
      return { expired: true };
    }
    const [[order]] = await connection.execute(
      'SELECT id, customer_id, service_code, status, driver_id, version, updated_at FROM orders WHERE id = $1 FOR UPDATE',
      [offer.order_id]
    );
    const expectedOfferStatus = order?.service_code === 'FOOD' ? 'READY_FOR_PICKUP' : 'CREATED';
    if (order) assertServiceReleased(config, order.service_code, 'Penerimaan tawaran');
    if (order && !order.driver_id && order.status === expectedOfferStatus && Date.now() - new Date(order.updated_at).getTime() >= 10 * 60_000) {
      await markOrderNoDriver(connection, order);
      return { noDriver: true };
    }
    if (!order || order.driver_id || order.status !== expectedOfferStatus) {
      throw new AppError(409, 'ORDER_UNAVAILABLE', 'Pesanan sudah diambil atau tidak lagi tersedia.');
    }

    await connection.execute(
      `UPDATE order_offers SET status = 'ACCEPTED', responded_at = NOW()
       WHERE id = $1 AND status = 'OFFERED'`,
      [offer.id]
    );
    await connection.execute(
      `UPDATE order_offers SET status = 'DECLINED', responded_at = NOW()
       WHERE order_id = $1 AND id <> $2 AND status = 'OFFERED'`,
      [offer.order_id, offer.id]
    );
    const assignedStatus = ['FOOD', 'DELIVERY'].includes(order.service_code) ? 'DRIVER_ASSIGNED' : 'ACCEPTED';
    const [updatedOrders] = await connection.execute(
      `UPDATE orders
          SET driver_id = $1, status = $2, version = version + 1
        WHERE id = $3 AND driver_id IS NULL AND status = $4
        RETURNING version`,
      [driver.id, assignedStatus, offer.order_id, expectedOfferStatus]
    );
    await connection.execute(
      `INSERT INTO order_status_history (order_id, from_status, to_status, actor_role)
       VALUES ($1, $2, $3, 'driver')`,
      [offer.order_id, expectedOfferStatus, assignedStatus]
    );
    await connection.execute(
      `UPDATE notifications
          SET type = 'DRIVER_ASSIGNED', title = 'Driver ditemukan',
              body = 'Driver telah menerima pesanan Anda.', payload = $1::jsonb
        WHERE id = (
          SELECT id FROM notifications
           WHERE user_id = $2 AND type = 'ORDER_CREATED'
             AND payload->>'orderId' = $3
           ORDER BY created_at DESC
           LIMIT 1
        )`,
      [JSON.stringify({ orderId: String(offer.order_id), driverId: String(driver.id) }), order.customer_id, String(offer.order_id)]
    );
    return {
      orderId: offer.order_id,
      customerId: order.customer_id,
      status: assignedStatus,
      version: updatedOrders[0]?.version ?? order.version + 1,
    };
  });

  if (result.expired) throw new AppError(409, 'OFFER_EXPIRED', 'Waktu menerima tawaran 30 detik telah berakhir.');
  if (result.noDriver) throw new AppError(409, 'ORDER_NO_DRIVER', 'Waktu pencarian 10 menit telah berakhir. Pelanggan dapat memesan kembali.');

  return { data: { orderId: String(result.orderId), status: result.status, version: result.version } };
}

export async function rejectOffer({ db, req }) {
  const driver = await getDriverRecord(db, req.auth);
  const [rows] = await db.query(
    `UPDATE order_offers
        SET status = 'DECLINED', responded_at = NOW()
      WHERE id = $1 AND driver_id = $2 AND status = 'OFFERED'
      RETURNING id`,
    [req.body.offerId, driver.id]
  );
  if (!rows[0]) {
    throw new AppError(409, 'OFFER_UNAVAILABLE', 'Tawaran tidak tersedia untuk driver ini.');
  }
  return {
    data: { offerId: String(req.body.offerId), status: 'DECLINED' },
    meta: { reassignPolicy: 'PENDING_D-23' },
  };
}

export async function listOrders({ db, req }) {
  const { page = 1, limit = 20, status, statusGroup, serviceCode, search, from, to, sortBy, sortOrder, view } =
    req.validated?.query ?? {};
  const clauses = [];
  const params = [];

  if (req.auth.role === 'customer') {
    const userId = await getUserId(db, req.auth);
    clauses.push(`o.customer_id = $${params.length + 1}`);
    params.push(userId);
  } else if (req.auth.role === 'driver') {
    const driver = await getDriverRecord(db, req.auth);
    clauses.push(`o.driver_id = $${params.length + 1}`);
    params.push(driver.id);
  }
  if (status) {
    clauses.push(`o.status = $${params.length + 1}`);
    params.push(status);
  }
  if (serviceCode) {
    clauses.push(`o.service_code = $${params.length + 1}`);
    params.push(serviceCode);
  }
  const statusGroups = {
    active: "('CREATED','SEARCHING','ACCEPTED','MERCHANT_ACCEPTED','PREPARING','READY_FOR_PICKUP','DRIVER_ASSIGNED','DRIVER_EN_ROUTE','DRIVER_ARRIVED','PICKED_UP','IN_TRANSIT','IN_TRIP')",
    completed: "('COMPLETED','DELIVERED')",
    cancelled: "('CANCELLED')",
    unsuccessful: "('NO_DRIVER')",
  };
  if (statusGroup) clauses.push(`o.status IN ${statusGroups[statusGroup]}`);
  if (search) {
    clauses.push(`(POSITION(LOWER($${params.length + 1}) IN LOWER(o.public_id)) > 0 OR o.id::text = $${params.length + 1})`);
    params.push(search.toLowerCase());
  }
  if (from) {
    clauses.push(`o.created_at >= $${params.length + 1}::timestamptz`);
    params.push(from);
  }
  if (to) {
    clauses.push(`o.created_at < $${params.length + 1}::timestamptz`);
    params.push(to);
  }
  const where = clauses.length ? `WHERE ${clauses.join(' AND ')}` : '';
  const sortColumn = sortBy === 'status' ? 'o.status' : 'o.created_at';
  const direction = sortOrder === 'asc' ? 'ASC' : 'DESC';
  const [[countRows], [rows]] = await Promise.all([
    db.query(`SELECT COUNT(*) AS total FROM orders o ${where}`, params),
    db.query(
      `SELECT o.*, p.status AS payment_status, p.method AS payment_method, p.amount,
              u.name AS customer_name
         FROM orders o
         LEFT JOIN payments p ON p.order_id = o.id
         LEFT JOIN users u ON u.id = o.customer_id
         ${where}
        ORDER BY ${sortColumn} ${direction}, o.id DESC
        LIMIT $${params.length + 1} OFFSET $${params.length + 2}`,
      [...params, limit, (page - 1) * limit]
    ),
  ]);

  return {
    data: rows.map((row) => ({
      ...serializeOrder(row),
      customerName: row.customer_name ?? 'Pelanggan',
      paymentMethod: row.payment_method,
      amount: row.amount,
    })),
    meta: { page, limit, total: Number(countRows[0]?.total ?? 0), view: view ?? 'orders' },
  };
}

export async function getOrderDetail({ db, req }) {
  const userId = await getUserId(db, req.auth);
  const [rows] = await db.query(
    `SELECT o.*, p.status AS payment_status, p.method AS payment_method, p.amount,
            u.name AS customer_name, du.name AS driver_name
       FROM orders o
       LEFT JOIN payments p ON p.order_id = o.id
       LEFT JOIN users u ON u.id = o.customer_id
       LEFT JOIN drivers d ON d.id = o.driver_id
       LEFT JOIN users du ON du.id = d.user_id
      WHERE o.id = $1 LIMIT 1`,
    [req.params.id]
  );
  const order = rows[0];
  if (!order) throw new AppError(404, 'ORDER_NOT_FOUND', 'Pesanan tidak ditemukan.');
  if (req.auth.role === 'customer' && String(order.customer_id) !== String(userId)) {
    throw new AppError(403, 'FORBIDDEN', 'Pesanan ini bukan milik Anda.');
  }
  if (req.auth.role === 'driver') {
    const driver = await getDriverRecord(db, req.auth);
    if (String(order.driver_id) !== String(driver.id)) {
      throw new AppError(403, 'FORBIDDEN', 'Pesanan ini tidak ditugaskan kepada Anda.');
    }
  }
  const [history] = await db.query(
    `SELECT from_status, to_status, actor_role, created_at
       FROM order_status_history WHERE order_id = $1 ORDER BY created_at, id`,
    [order.id]
  );
  return {
    data: {
      ...serializeOrder(order),
      customerName: order.customer_name ?? 'Pelanggan',
      driverName: order.driver_name,
      paymentMethod: order.payment_method,
      amount: order.amount,
      history: history.map((item) => ({
        fromStatus: item.from_status,
        toStatus: item.to_status,
        actorRole: item.actor_role,
        createdAt: item.created_at,
      })),
    },
  };
}

export async function getPayment({ db, req }) {
  const [rows] = await db.query(
    `SELECT p.id, p.order_id, p.method, p.payment_type, p.status, p.amount, p.confirmed_at,
            p.provider_order_id, p.payment_url, o.customer_id, o.driver_id,
            latest_attempt.expires_at AS expires_at,
            latest_attempt.status AS latest_attempt_status,
            o.status AS order_status,
            (SELECT COUNT(*) FROM payment_attempts pa WHERE pa.order_id = p.order_id) AS attempt_count
       FROM payments p JOIN orders o ON o.id = p.order_id
       LEFT JOIN LATERAL (
         SELECT expires_at, status FROM payment_attempts pa
          WHERE pa.order_id = p.order_id
          ORDER BY pa.attempt_number DESC LIMIT 1
       ) latest_attempt ON TRUE
      WHERE p.order_id = $1 LIMIT 1`,
    [req.params.id]
  );
  const payment = rows[0];
  if (!payment) throw new AppError(404, 'PAYMENT_NOT_FOUND', 'Pembayaran tidak ditemukan.');
  if (req.auth.role === 'customer') {
    const userId = await getUserId(db, req.auth);
    if (payment.customer_id !== userId) throw new AppError(403, 'FORBIDDEN', 'Akses ditolak.');
  }
  if (req.auth.role === 'driver') {
    const driver = await getDriverRecord(db, req.auth);
    if (payment.driver_id !== driver.id) throw new AppError(403, 'FORBIDDEN', 'Akses ditolak.');
  }
  const config = req.app?.locals?.config;
  const maxAttempts = config?.integrations?.midtransMaxAttempts;
  const attemptsUsed = Number(payment.attempt_count ?? 0);
  const retryConfigured = Number.isInteger(maxAttempts) && maxAttempts > 0;
  const isLocalMock = !config?.isProduction && Boolean(config?.runtime?.allowLocalPaymentMock) &&
    LOCAL_MOCK_PAYMENT_METHODS.includes(payment.method);
  const digitalConfigured = retryConfigured && (isLocalMock || isMidtransRuntimeReady(config));
  const servicePayable = ['COMPLETED', 'DELIVERED'].includes(payment.order_status);
  const expiresAt = payment.expires_at ? new Date(payment.expires_at).getTime() : null;
  const latestAttemptExpired = payment.status === 'PENDING' && expiresAt !== null && expiresAt <= Date.now();
  const effectiveStatus = latestAttemptExpired ? 'EXPIRED' : payment.status;
  const canRetry = (effectiveStatus === 'PENDING' && attemptsUsed === 0) ||
    ['FAILED', 'EXPIRED', 'CANCELLED'].includes(effectiveStatus);
  return {
    data: {
      id: String(payment.id),
      orderId: String(payment.order_id),
      method: payment.method,
      paymentType: payment.payment_type,
      status: effectiveStatus,
      amount: payment.amount,
      confirmedAt: payment.confirmed_at,
      paymentUrl: latestAttemptExpired ? null : payment.payment_url,
      expiresAt: payment.expires_at,
      providerOrderId: payment.provider_order_id,
      orderStatus: payment.order_status,
      attemptCount: attemptsUsed,
      maxAttempts: retryConfigured ? maxAttempts : null,
      digitalRetryConfigured: digitalConfigured,
      isLocalMock,
      latestAttemptStatus: latestAttemptExpired ? 'EXPIRED' : payment.latest_attempt_status,
      canStartPayment: (payment.method === PAYMENT_METHODS.MIDTRANS || isLocalMock) &&
        servicePayable && canRetry && !payment.payment_url && digitalConfigured && attemptsUsed < maxAttempts,
      canFallbackToCash: (payment.method === PAYMENT_METHODS.MIDTRANS || isLocalMock) &&
        servicePayable && ['FAILED', 'EXPIRED', 'CANCELLED'].includes(effectiveStatus),
    },
    meta: {
      provider: isLocalMock ? 'local_mock' : (payment.method === PAYMENT_METHODS.MIDTRANS ? 'midtrans' : null),
      gateIds: ['TD-34'],
    },
  };
}

export async function confirmCashPayment({ db, req }) {
  const driver = await getDriverRecord(db, req.auth);
  const config = req.app?.locals?.config;
  const result = await db.withTransaction(async (connection) => {
    const [[order]] = await connection.execute(
      'SELECT id, customer_id, service_code, status, driver_id FROM orders WHERE id = $1 FOR UPDATE',
      [req.params.id]
    );
    if (!order) throw new AppError(404, 'ORDER_NOT_FOUND', 'Pesanan tidak ditemukan.');
    assertServiceReleased(config, order.service_code, 'Konfirmasi pembayaran Tunai');
    if (String(order.driver_id) !== String(driver.id)) {
      throw new AppError(403, 'FORBIDDEN', 'Pesanan ini tidak ditugaskan kepada Driver ini.');
    }
    if (order.status !== 'COMPLETED' &&
        !(['FOOD', 'DELIVERY'].includes(order.service_code) && order.status === 'DELIVERED')) {
      throw new AppError(409, 'ORDER_NOT_COMPLETED', 'Pembayaran Tunai dicatat setelah layanan selesai.');
    }

    const [[payment]] = await connection.execute(
      'SELECT id, method, status, amount FROM payments WHERE order_id = $1 FOR UPDATE',
      [order.id]
    );
    if (!payment || payment.method !== 'CASH') {
      throw new AppError(409, 'CASH_PAYMENT_NOT_FOUND', 'Pembayaran Tunai tidak ditemukan.');
    }
    if (payment.status === 'PAID') {
      return { orderId: order.id, customerId: order.customer_id, replayed: true };
    }
    if (payment.status !== 'PENDING') {
      throw new AppError(409, 'PAYMENT_NOT_PAYABLE', 'Status pembayaran tidak dapat dikonfirmasi sebagai Tunai.');
    }
    if (payment.amount == null) {
      throw new AppError(409, 'PAYMENT_AMOUNT_NOT_SET', 'Nominal pesanan belum ditetapkan backend.');
    }

    await connection.execute(
      "UPDATE payments SET status = 'PAID', confirmed_at = NOW() WHERE id = $1 AND status = 'PENDING'",
      [payment.id]
    );
    await connection.execute(
      "UPDATE orders SET payment_status = 'PAID' WHERE id = $1",
      [order.id]
    );
    await capturePromoIfPaid(connection, order.id);
    await finalizeDriverEarning(connection, order.id);
    return { orderId: order.id, customerId: order.customer_id, replayed: false };
  });

  if (!result.replayed) {
    await notify(
      db,
      result.customerId,
      'PAYMENT_CONFIRMED',
      'Pembayaran diterima',
      'Driver telah mencatat pembayaran Tunai untuk pesanan yang selesai.',
      { orderId: String(result.orderId) }
    );
  }
  return {
    data: { orderId: String(result.orderId), paymentStatus: 'PAID' },
    meta: { replayed: result.replayed },
  };
}

const EXPECTED_FROM_STATUS = Object.freeze({
  START_PICKUP: 'ACCEPTED',
  DRIVER_ARRIVED: 'DRIVER_EN_ROUTE',
  START_TRIP: 'DRIVER_ARRIVED',
  COMPLETE_TRIP: 'IN_TRIP',
  PICKUP_PACKAGE: 'DRIVER_ARRIVED',
  START_DELIVERY: 'PICKED_UP',
  COMPLETE_DELIVERY: 'IN_TRANSIT',
});

const SERVICE_EVENT_STATUSES = Object.freeze({
  PICKUP_PACKAGE: 'PICKED_UP',
  START_DELIVERY: 'IN_TRANSIT',
  COMPLETE_DELIVERY: 'DELIVERED',
});

export async function recordTripEvent({ db, req }) {
  const driver = await getDriverRecord(db, req.auth);
  const config = req.app?.locals?.config;
  let nextStatus = TRIP_EVENT_STATUS[req.body.event];
  const expectedFromStatus = EXPECTED_FROM_STATUS[req.body.event];
  const result = await db.withTransaction(async (connection) => {
    const [[order]] = await connection.execute(
      `SELECT o.id, o.customer_id, o.service_code, o.status, o.driver_id, o.version,
              s.photo_ref AS handover_photo_ref
         FROM orders o LEFT JOIN shipment_details s ON s.order_id = o.id
        WHERE o.id = $1 FOR UPDATE OF o`,
      [req.params.id]
    );
    if (!order || String(order.driver_id) !== String(driver.id)) {
      throw new AppError(403, 'FORBIDDEN', 'Pesanan tidak ditugaskan kepada driver ini.');
    }
    assertServiceReleased(config, order.service_code, 'Pembaruan perjalanan');
    const isCr001 = ['FOOD', 'DELIVERY'].includes(order.service_code);
    if (isCr001 && !SERVICE_EVENT_STATUSES[req.body.event] && req.body.event !== 'START_PICKUP' && req.body.event !== 'DRIVER_ARRIVED') {
      throw new AppError(422, 'EVENT_NOT_SUPPORTED_FOR_SERVICE', 'Event perjalanan ini tidak berlaku untuk pesanan Makanan/Kirim.');
    }
    if (isCr001 && req.body.event === 'START_PICKUP' && order.status !== 'DRIVER_ASSIGNED') {
      throw new AppError(409, 'INVALID_ORDER_TRANSITION', 'Driver hanya dapat memulai perjalanan menuju jemput setelah ditugaskan.');
    }
    if (isCr001 && req.body.event === 'DRIVER_ARRIVED' && order.status !== 'DRIVER_EN_ROUTE') {
      throw new AppError(409, 'INVALID_ORDER_TRANSITION', 'Driver harus memulai perjalanan ke titik jemput terlebih dahulu.');
    }
    nextStatus = isCr001
      ? (SERVICE_EVENT_STATUSES[req.body.event] ?? TRIP_EVENT_STATUS[req.body.event])
      : TRIP_EVENT_STATUS[req.body.event];
    const serviceExpectedStatus = isCr001 && req.body.event === 'START_PICKUP'
      ? 'DRIVER_ASSIGNED'
      : isCr001 && req.body.event === 'DRIVER_ARRIVED'
        ? 'DRIVER_EN_ROUTE'
        : expectedFromStatus;
    if (order.status !== serviceExpectedStatus) {
      throw new AppError(409, 'INVALID_ORDER_TRANSITION', `Transisi ${req.body.event} tidak valid dari status ${order.status}.`);
    }
    if (order.version !== req.body.version) {
      throw new AppError(409, 'VERSION_CONFLICT', 'Status pesanan sudah berubah. Muat ulang dan coba lagi.', [
        { currentVersion: order.version },
      ]);
    }
    if (order.service_code === 'DELIVERY' && req.body.event === 'COMPLETE_DELIVERY' &&
        (!order.handover_photo_ref || order.handover_photo_ref.startsWith('simulation-placeholder:'))) {
      throw new AppError(409, 'HANDOVER_PHOTO_REQUIRED', 'Unggah foto bukti serah-terima sebelum menandai Kirim selesai.');
    }
    await connection.execute(
      `UPDATE orders SET status = $1, version = version + 1 WHERE id = $2`,
      [nextStatus, order.id]
    );
    if (nextStatus === 'COMPLETED' || nextStatus === 'DELIVERED') {
      await capturePromoIfPaid(connection, order.id);
    }
    await connection.execute(
      `INSERT INTO order_status_history (order_id, from_status, to_status, actor_role, note)
       VALUES ($1, $2, $3, 'driver', $4)`,
      [order.id, order.status, nextStatus, req.body.event]
    );
    if (nextStatus === 'DRIVER_ARRIVED') {
      await connection.execute(
        `INSERT INTO notifications (user_id, type, title, body, payload)
         VALUES ($1, 'DRIVER_ARRIVED', 'Driver sudah tiba', 'Driver telah tiba di titik jemput.', $2::jsonb)`,
        [order.customer_id, JSON.stringify({ orderId: String(order.id) })]
      );
    }
    if (nextStatus === 'COMPLETED' || nextStatus === 'DELIVERED') {
      await connection.execute(
        `INSERT INTO driver_earnings (driver_id, order_id, amount, status)
         VALUES ($1, $2, NULL, 'PENDING_RULE')
         ON CONFLICT (order_id) DO NOTHING`,
        [driver.id, order.id]
      );
      await finalizeDriverEarning(connection, order.id);
    }
    return { orderId: order.id, customerId: order.customer_id, nextStatus };
  });

  if (result.nextStatus === 'COMPLETED' || result.nextStatus === 'DELIVERED') {
    await notify(
      db,
      result.customerId,
      'ORDER_COMPLETED',
      'Layanan selesai',
      'Pesanan selesai. Pembayaran Tunai masih menunggu konfirmasi sesuai aturan yang berlaku.'
    );
  }

  return {
    data: {
      orderId: String(result.orderId),
      status: result.nextStatus,
      version: req.body.version + 1,
    },
  };
}

export async function cancelOrder({ db, req }) {
  const config = req.app?.locals?.config;
  const userId = await getUserId(db, req.auth);
  const driver = req.auth.role === 'driver' ? await getDriverRecord(db, req.auth) : null;
  const isCustomer = req.auth.role === 'customer';
  const [rows] = await db.query(
    `SELECT id, customer_id, driver_id, service_code, status, version
       FROM orders WHERE id = $1 LIMIT 1`,
    [req.params.id]
  );
  const order = rows[0];
  if (!order) throw new AppError(404, 'ORDER_NOT_FOUND', 'Pesanan tidak ditemukan.');
  assertServiceReleased(config, order.service_code, 'Pembatalan pesanan');
  if (isCustomer && String(order.customer_id) !== String(userId)) {
    throw new AppError(403, 'FORBIDDEN', 'Pesanan ini bukan milik Anda.');
  }
  if (!isCustomer && (!driver || String(order.driver_id) !== String(driver.id))) {
    throw new AppError(403, 'FORBIDDEN', 'Pesanan ini tidak ditugaskan kepada Driver ini.');
  }

  const cancellableStatuses = isCustomer
    ? new Set(['CREATED', 'SEARCHING', 'ACCEPTED', 'DRIVER_EN_ROUTE', 'DRIVER_ARRIVED'])
    : new Set(['ACCEPTED', 'DRIVER_EN_ROUTE', 'DRIVER_ARRIVED']);
  const canCancel = cancellableStatuses.has(order.status);
  if (req.body.action === 'preview') {
    return {
      data: {
        orderId: String(order.id),
        status: order.status,
        version: Number(order.version),
        canCancel,
        cancellationFee: null,
        feeStatus: 'NOT_CHARGED_PENDING_POLICY',
      },
    };
  }
  if (!canCancel) {
    throw new AppError(409, 'ORDER_NOT_CANCELLABLE', 'Pesanan tidak dapat dibatalkan pada status ini.');
  }
  if (Number(order.version) !== req.body.version) {
    throw new AppError(409, 'VERSION_CONFLICT', 'Status pesanan sudah berubah. Muat ulang lalu coba lagi.', [
      { currentVersion: Number(order.version) },
    ]);
  }

  const result = await db.withTransaction(async (connection) => {
    const [[locked]] = await connection.execute(
      `SELECT id, customer_id, driver_id, service_code, status, version
         FROM orders WHERE id = $1 FOR UPDATE`,
      [req.params.id]
    );
    if (!locked || locked.status !== order.status || Number(locked.version) !== req.body.version) {
      throw new AppError(409, 'VERSION_CONFLICT', 'Status pesanan sudah berubah. Muat ulang lalu coba lagi.');
    }
    if (
      (isCustomer && String(locked.customer_id) !== String(userId)) ||
      (!isCustomer && String(locked.driver_id) !== String(driver.id))
    ) {
      throw new AppError(403, 'FORBIDDEN', 'Pesanan ini tidak lagi berada pada akun Anda.');
    }
    await connection.execute(
      `UPDATE orders SET status = 'CANCELLED', version = version + 1 WHERE id = $1`,
      [locked.id]
    );
    await connection.execute(
      `UPDATE payments SET status = 'CANCELLED' WHERE order_id = $1 AND status IN ('PENDING', 'UNPAID')`,
      [locked.id]
    );
    await updatePromoRedemption(connection, locked.id, 'RELEASED', { reason: 'CANCELLED_BEFORE_SERVICE' });
    await connection.execute(
      `INSERT INTO order_status_history (order_id, from_status, to_status, actor_role, note)
       VALUES ($1, $2, 'CANCELLED', $3, $4)`,
      [locked.id, locked.status, req.auth.role, req.body.reason.trim()]
    );
    await connection.execute(
      `INSERT INTO audit_logs (actor_id, actor_role, action, target_type, target_id, metadata)
       VALUES ($1, $2, 'ORDER_CANCELLED', 'order', $3, $4::jsonb)`,
      [userId, req.auth.role, String(locked.id), JSON.stringify({ fromStatus: locked.status, reason: req.body.reason.trim() })]
    );
    let otherUserId = locked.customer_id;
    if (isCustomer) {
      const [[driverUser]] = await connection.execute(
        'SELECT user_id FROM drivers WHERE id = $1',
        [locked.driver_id]
      );
      otherUserId = driverUser?.user_id ?? null;
    }
    if (otherUserId) {
      await connection.execute(
        `INSERT INTO notifications (user_id, type, title, body, payload)
         VALUES ($1, 'ORDER_CANCELLED', 'Pesanan dibatalkan', $2, $3::jsonb)`,
        [
          otherUserId,
          `Pesanan dibatalkan oleh ${isCustomer ? 'Pelanggan' : 'Driver'}.`,
          JSON.stringify({ orderId: String(locked.id) }),
        ]
      );
    }
    return { orderId: locked.id };
  });
  return {
    data: {
      orderId: String(result.orderId),
      status: 'CANCELLED',
      version: req.body.version + 1,
      cancellationFee: null,
      feeStatus: 'NOT_CHARGED_PENDING_POLICY',
    },
  };
}

export async function listEarnings({ db, req }) {
  const driver = await getDriverRecord(db, req.auth);
  const { page = 1, limit = 20 } = req.validated?.query ?? {};
  const [[countRows], [rows]] = await Promise.all([
    db.query('SELECT COUNT(*) AS total FROM driver_earnings WHERE driver_id = $1', [driver.id]),
    db.query(
      `SELECT de.id, de.order_id, de.amount, de.status, de.created_at,
              o.public_id, o.service_code
         FROM driver_earnings de
         JOIN orders o ON o.id = de.order_id
        WHERE de.driver_id = $1
        ORDER BY de.created_at DESC LIMIT $2 OFFSET $3`,
      [driver.id, limit, (page - 1) * limit]
    ),
  ]);
  return {
    data: rows.map((row) => ({
      id: String(row.id),
      orderId: String(row.order_id),
      publicId: row.public_id,
      serviceCode: row.service_code,
      amount: row.amount,
      status: row.status,
      createdAt: row.created_at,
    })),
    meta: { page, limit, total: Number(countRows[0]?.total ?? 0), commissionRate: 0.15, driverShareRate: 0.85 },
  };
}
