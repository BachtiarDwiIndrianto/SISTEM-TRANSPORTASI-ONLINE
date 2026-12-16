import { randomUUID } from 'node:crypto';
import { AppError } from '../middlewares/errorHandler.js';
import { getDriverRecord, getUserId } from './identity.js';

const ACTIVE_ORDER_STATUSES = new Set(['CREATED', 'SEARCHING', 'ACCEPTED', 'DRIVER_EN_ROUTE', 'IN_TRIP']);
const TRIP_EVENT_STATUS = Object.freeze({
  START_PICKUP: 'DRIVER_EN_ROUTE',
  START_TRIP: 'IN_TRIP',
  COMPLETE_TRIP: 'COMPLETED',
});
const VEHICLE_SERVICE = Object.freeze({ MOTOR: 'OJEK', MOBIL: 'MOBIL' });

function assertLocalService(config, serviceCode) {
  if (!config?.runtime?.allowLocalServiceRuntime || !['OJEK', 'MOBIL'].includes(serviceCode)) {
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
    'SELECT id, code, name FROM services WHERE id = ? LIMIT 1',
    [serviceId]
  );
  if (!rows[0]) throw new AppError(422, 'SERVICE_NOT_FOUND', 'Layanan tidak ditemukan.');
  return rows[0];
}

async function notify(db, userId, type, title, body, payload = null) {
  await db.query(
    `INSERT INTO notifications (user_id, type, title, body, payload)
     VALUES (?, ?, ?, ?, ?)`,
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
    note: row.note,
    createdAt: row.created_at,
    updatedAt: row.updated_at,
  };
}

export async function listServices({ db, req }) {
  const enabled = Boolean(req.app?.locals?.config?.runtime?.allowLocalServiceRuntime);
  const [rows] = await db.query('SELECT id, code, name, is_available_for_new_orders FROM services ORDER BY id');
  return {
    data: rows.map((row) => ({
      serviceId: String(row.id),
      code: row.code,
      name: row.name,
      isAvailableForNewOrders: enabled && ['OJEK', 'MOBIL'].includes(row.code),
      releasePhaseConfigured: false,
    })),
  };
}

export async function createEstimate({ db, req }) {
  const service = await resolveService(db, req.body.serviceId);
  assertLocalService(req.app?.locals?.config, service.code);

  const estimateRef = randomUUID();
  return {
    status: 422,
    data: {
      estimateRef,
      serviceCode: service.code,
      fare: null,
      breakdown: null,
      isFinal: false,
    },
    meta: {
      code: 'RULES_NOT_CONFIGURED',
      gateIds: ['TD-11', 'D-25'],
      message: 'Formula tarif belum disetujui. Referensi estimasi dibuat tanpa nominal.',
    },
  };
}

export async function createOrder({ db, req }) {
  const config = req.app?.locals?.config;
  const service = await resolveService(db, req.body.serviceId);
  assertLocalService(config, service.code);
  const customerId = await getUserId(db, req.auth);

  const [existing] = await db.query(
    `SELECT o.*, p.method, p.status AS payment_status
       FROM orders o LEFT JOIN payments p ON p.order_id = o.id
      WHERE o.idempotency_key = ? LIMIT 1`,
    [req.idempotencyKey]
  );
  if (existing[0]) {
    return { data: serializeOrder(existing[0]), meta: { replayed: true } };
  }

  const publicId = `OJ-${randomUUID().slice(0, 8).toUpperCase()}`;
  const result = await db.withTransaction(async (connection) => {
    const [insert] = await connection.execute(
      `INSERT INTO orders
        (public_id, customer_id, service_code, pickup_lat, pickup_lng, dropoff_lat, dropoff_lng,
         status, payment_status, note, idempotency_key)
       VALUES (?, ?, ?, ?, ?, ?, ?, 'CREATED', 'PENDING', ?, ?)`,
      [
        publicId,
        customerId,
        service.code,
        req.body.pickup.latitude,
        req.body.pickup.longitude,
        req.body.dropoff.latitude,
        req.body.dropoff.longitude,
        req.body.note ?? null,
        req.idempotencyKey,
      ]
    );
    const orderId = insert.insertId;
    await connection.execute(
      `INSERT INTO order_status_history (order_id, from_status, to_status, actor_role)
       VALUES (?, NULL, 'CREATED', 'customer')`,
      [orderId]
    );
    await connection.execute(
      `INSERT INTO payments (order_id, method, status, amount)
       VALUES (?, 'CASH', 'PENDING', NULL)`,
      [orderId]
    );
    await connection.execute(
      `INSERT INTO notifications (user_id, type, title, body, payload)
       VALUES (?, 'ORDER_CREATED', 'Pesanan dibuat', 'Pesanan Anda sedang mencari Driver.', ?)`,
      [customerId, JSON.stringify({ orderId: String(orderId), estimateRef: req.body.estimateRef })]
    );
    const [rows] = await connection.execute(
      `SELECT o.*, p.status AS payment_status
         FROM orders o LEFT JOIN payments p ON p.order_id = o.id
        WHERE o.id = ? LIMIT 1`,
      [orderId]
    );
    return rows[0];
  });

  return { status: 201, data: serializeOrder(result), meta: { replayed: false } };
}

export async function listOffers({ db, req }) {
  const driver = await getDriverRecord(db, req.auth);
  if (driver.availability_status !== 'ONLINE') {
    throw new AppError(403, 'DRIVER_OFFLINE', 'Driver harus ONLINE untuk melihat tawaran.');
  }
  const [vehicles] = await db.query(
    'SELECT vehicle_type FROM vehicles WHERE driver_id = ?',
    [driver.id]
  );
  const serviceCodes = [
    ...new Set(vehicles.map((vehicle) => VEHICLE_SERVICE[vehicle.vehicle_type]).filter(Boolean)),
  ];
  if (serviceCodes.length === 0) return { data: [] };

  const placeholders = serviceCodes.map(() => '?').join(',');
  await db.query(
    `INSERT IGNORE INTO order_offers (order_id, driver_id, status)
     SELECT o.id, ?, 'OFFERED'
       FROM orders o
      WHERE o.status = 'CREATED' AND o.driver_id IS NULL
        AND o.service_code IN (${placeholders})
        AND NOT EXISTS (
          SELECT 1 FROM order_offers oo
           WHERE oo.order_id = o.id AND oo.driver_id = ?
        )`,
    [driver.id, ...serviceCodes, driver.id]
  );

  const [rows] = await db.query(
    `SELECT oo.id AS offer_id, o.id, o.public_id, o.service_code, o.pickup_lat, o.pickup_lng,
            o.dropoff_lat, o.dropoff_lng, o.created_at
       FROM order_offers oo
       JOIN orders o ON o.id = oo.order_id
      WHERE oo.driver_id = ? AND oo.status = 'OFFERED'
        AND o.status = 'CREATED' AND o.driver_id IS NULL
      ORDER BY o.created_at, o.id`,
    [driver.id]
  );

  return {
    data: rows.map((row) => ({
      offerId: String(row.offer_id),
      orderId: String(row.id),
      publicId: row.public_id,
      serviceCode: row.service_code,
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
  const result = await db.withTransaction(async (connection) => {
    const [[offer]] = await connection.execute(
      'SELECT id, order_id, driver_id, status FROM order_offers WHERE id = ? FOR UPDATE',
      [req.body.offerId]
    );
    if (!offer || offer.driver_id !== driver.id || offer.status !== 'OFFERED') {
      throw new AppError(409, 'OFFER_UNAVAILABLE', 'Tawaran tidak tersedia untuk driver ini.');
    }
    const [[order]] = await connection.execute(
      'SELECT id, customer_id, status, driver_id, version FROM orders WHERE id = ? FOR UPDATE',
      [offer.order_id]
    );
    if (!order || order.driver_id || order.status !== 'CREATED') {
      throw new AppError(409, 'ORDER_UNAVAILABLE', 'Pesanan sudah diambil atau tidak lagi tersedia.');
    }

    await connection.execute(
      `UPDATE order_offers SET status = 'ACCEPTED', responded_at = NOW(3)
       WHERE id = ? AND status = 'OFFERED'`,
      [offer.id]
    );
    await connection.execute(
      `UPDATE order_offers SET status = 'DECLINED', responded_at = NOW(3)
       WHERE order_id = ? AND id <> ? AND status = 'OFFERED'`,
      [offer.order_id, offer.id]
    );
    await connection.execute(
      `UPDATE orders
          SET driver_id = ?, status = 'ACCEPTED', version = version + 1
        WHERE id = ? AND driver_id IS NULL AND status = 'CREATED'`,
      [driver.id, offer.order_id]
    );
    await connection.execute(
      `INSERT INTO order_status_history (order_id, from_status, to_status, actor_role)
       VALUES (?, 'CREATED', 'ACCEPTED', 'driver')`,
      [offer.order_id]
    );
    await connection.execute(
      `UPDATE notifications
          SET type = 'DRIVER_ASSIGNED', title = 'Driver ditemukan',
              body = 'Driver telah menerima pesanan Anda.', payload = ?
        WHERE user_id = ? AND type = 'ORDER_CREATED'
          AND JSON_EXTRACT(payload, '$.orderId') = ?
        ORDER BY created_at DESC LIMIT 1`,
      [JSON.stringify({ orderId: String(offer.order_id), driverId: String(driver.id) }), order.customer_id, String(offer.order_id)]
    );
    return { orderId: offer.order_id, customerId: order.customer_id };
  });

  return { data: { orderId: String(result.orderId), status: 'ACCEPTED' } };
}

export async function rejectOffer({ db, req }) {
  const driver = await getDriverRecord(db, req.auth);
  const [result] = await db.query(
    `UPDATE order_offers
        SET status = 'DECLINED', responded_at = NOW(3)
      WHERE id = ? AND driver_id = ? AND status = 'OFFERED'`,
    [req.body.offerId, driver.id]
  );
  if (result.affectedRows === 0) {
    throw new AppError(409, 'OFFER_UNAVAILABLE', 'Tawaran tidak tersedia untuk driver ini.');
  }
  return {
    data: { offerId: String(req.body.offerId), status: 'DECLINED' },
    meta: { reassignPolicy: 'PENDING_D-23' },
  };
}

export async function listOrders({ db, req }) {
  const userId = await getUserId(db, req.auth);
  const { page = 1, limit = 20, status, view } = req.validated?.query ?? {};
  const clauses = [];
  const params = [];

  if (req.auth.role === 'customer') {
    clauses.push('o.customer_id = ?');
    params.push(userId);
  } else if (req.auth.role === 'driver') {
    const driver = await getDriverRecord(db, req.auth);
    clauses.push('o.driver_id = ?');
    params.push(driver.id);
  }
  if (status) {
    clauses.push('o.status = ?');
    params.push(status);
  }
  const where = clauses.length ? `WHERE ${clauses.join(' AND ')}` : '';
  const [[countRow], rows] = await Promise.all([
    db.query(`SELECT COUNT(*) AS total FROM orders o ${where}`, params),
    db.query(
      `SELECT o.*, p.status AS payment_status, p.method AS payment_method, p.amount
         FROM orders o LEFT JOIN payments p ON p.order_id = o.id
         ${where}
        ORDER BY o.created_at DESC
        LIMIT ? OFFSET ?`,
      [...params, limit, (page - 1) * limit]
    ),
  ]);

  return {
    data: rows.map((row) => ({
      ...serializeOrder(row),
      paymentMethod: row.payment_method,
      amount: row.amount,
    })),
    meta: { page, limit, total: countRow.total, view: view ?? 'orders' },
  };
}

export async function getOrderDetail({ db, req }) {
  const userId = await getUserId(db, req.auth);
  const [rows] = await db.query(
    `SELECT o.*, p.status AS payment_status, p.method AS payment_method, p.amount
       FROM orders o LEFT JOIN payments p ON p.order_id = o.id
      WHERE o.id = ? LIMIT 1`,
    [req.params.id]
  );
  const order = rows[0];
  if (!order) throw new AppError(404, 'ORDER_NOT_FOUND', 'Pesanan tidak ditemukan.');
  if (req.auth.role === 'customer' && order.customer_id !== userId) {
    throw new AppError(403, 'FORBIDDEN', 'Pesanan ini bukan milik Anda.');
  }
  if (req.auth.role === 'driver') {
    const driver = await getDriverRecord(db, req.auth);
    if (order.driver_id !== driver.id) {
      throw new AppError(403, 'FORBIDDEN', 'Pesanan ini tidak ditugaskan kepada Anda.');
    }
  }
  const [history] = await db.query(
    `SELECT from_status, to_status, actor_role, created_at
       FROM order_status_history WHERE order_id = ? ORDER BY created_at, id`,
    [order.id]
  );
  return {
    data: {
      ...serializeOrder(order),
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
    `SELECT p.id, p.order_id, p.method, p.status, p.amount, p.confirmed_at, o.customer_id, o.driver_id
       FROM payments p JOIN orders o ON o.id = p.order_id
      WHERE p.order_id = ? LIMIT 1`,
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
  return {
    data: {
      id: String(payment.id),
      orderId: String(payment.order_id),
      method: payment.method,
      status: payment.status,
      amount: payment.amount,
      confirmedAt: payment.confirmed_at,
      digitalRetryConfigured: false,
    },
    meta: { gateIds: ['TD-14', 'TD-34', 'CR001-TBD-08'] },
  };
}

export async function recordTripEvent({ db, req }) {
  const driver = await getDriverRecord(db, req.auth);
  const nextStatus = TRIP_EVENT_STATUS[req.body.event];
  const result = await db.withTransaction(async (connection) => {
    const [[order]] = await connection.execute(
      'SELECT id, customer_id, status, driver_id, version FROM orders WHERE id = ? FOR UPDATE',
      [req.params.id]
    );
    if (!order || order.driver_id !== driver.id) {
      throw new AppError(403, 'FORBIDDEN', 'Pesanan tidak ditugaskan kepada driver ini.');
    }
    if (order.version !== req.body.version) {
      throw new AppError(409, 'VERSION_CONFLICT', 'Status pesanan sudah berubah. Muat ulang dan coba lagi.', [
        { currentVersion: order.version },
      ]);
    }
    await connection.execute(
      `UPDATE orders SET status = ?, version = version + 1 WHERE id = ?`,
      [nextStatus, order.id]
    );
    await connection.execute(
      `INSERT INTO order_status_history (order_id, from_status, to_status, actor_role, note)
       VALUES (?, ?, ?, 'driver', ?)`,
      [order.id, order.status, nextStatus, req.body.event]
    );
    if (nextStatus === 'COMPLETED') {
      await connection.execute(
        `INSERT INTO driver_earnings (driver_id, order_id, amount, status)
         VALUES (?, ?, NULL, 'PENDING_RULE')
         ON DUPLICATE KEY UPDATE status = 'PENDING_RULE'`,
        [driver.id, order.id]
      );
    }
    return { orderId: order.id, customerId: order.customer_id, nextStatus };
  });

  if (result.nextStatus === 'COMPLETED') {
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
  const userId = await getUserId(db, req.auth);
  const [rows] = await db.query('SELECT id, customer_id, status FROM orders WHERE id = ? LIMIT 1', [req.params.id]);
  const order = rows[0];
  if (!order) throw new AppError(404, 'ORDER_NOT_FOUND', 'Pesanan tidak ditemukan.');
  if (order.customer_id !== userId) throw new AppError(403, 'FORBIDDEN', 'Pesanan ini bukan milik Anda.');
  if (!ACTIVE_ORDER_STATUSES.has(order.status)) {
    throw new AppError(409, 'ORDER_NOT_CANCELLABLE', 'Pesanan tidak dapat dibatalkan pada status ini.');
  }
  await db.withTransaction(async (connection) => {
    await connection.execute(
      `UPDATE orders SET status = 'CANCELLED', version = version + 1 WHERE id = ?`,
      [order.id]
    );
    await connection.execute(
      `UPDATE payments SET status = 'CANCELLED' WHERE order_id = ?`,
      [order.id]
    );
    await connection.execute(
      `INSERT INTO order_status_history (order_id, from_status, to_status, actor_role, note)
       VALUES (?, ?, 'CANCELLED', 'customer', ?)`,
      [order.id, order.status, req.body.reason ?? null]
    );
  });
  return { data: { orderId: String(order.id), status: 'CANCELLED' } };
}

export async function listEarnings({ db, req }) {
  const driver = await getDriverRecord(db, req.auth);
  const { page = 1, limit = 20 } = req.validated?.query ?? {};
  const [[countRow], rows] = await Promise.all([
    db.query('SELECT COUNT(*) AS total FROM driver_earnings WHERE driver_id = ?', [driver.id]),
    db.query(
      `SELECT id, order_id, amount, status, created_at
         FROM driver_earnings WHERE driver_id = ?
        ORDER BY created_at DESC LIMIT ? OFFSET ?`,
      [driver.id, limit, (page - 1) * limit]
    ),
  ]);
  return {
    data: rows.map((row) => ({
      id: String(row.id),
      orderId: String(row.order_id),
      amount: row.amount,
      status: row.status,
      createdAt: row.created_at,
    })),
    meta: { page, limit, total: countRow.total, formulaPending: true, gateIds: ['D-17'] },
  };
}
