import { AppError } from '../middlewares/errorHandler.js';
import { assertServiceReleased, listServices } from './orderService.js';
import { calculateSaw } from '../utils/saw.js';
import { DECISION_CRITERIA } from '../config/decisionSupport.js';

function percentage(numerator, denominator) {
  return denominator > 0 ? Math.round((numerator / denominator) * 10000) / 100 : 0;
}

function localSimulationRating(candidateId) {
  let hash = 2166136261;
  for (const character of String(candidateId)) {
    hash = Math.imul(hash ^ character.charCodeAt(0), 16777619);
  }
  return 3 + ((hash >>> 0) % 3);
}

export async function getAdminDecisionSupport({ db, req }) {
  const { from, to } = req.validated?.query ?? {};
  const criteria = DECISION_CRITERIA[req.validated?.query?.role ?? 'driver'];
  const role = req.validated?.query?.role ?? 'driver';
  const start = from ?? new Date(Date.now() - 30 * 24 * 60 * 60 * 1000).toISOString();
  const end = to ?? new Date().toISOString();

  let alternatives;
  if (role === 'driver') {
    const [rows] = await db.query(
      `WITH scoped_orders AS (
         SELECT o.id, o.driver_id, o.status,
                MIN(h.created_at) FILTER (WHERE h.to_status IN ('ACCEPTED', 'DRIVER_ASSIGNED')) AS accepted_at,
                MIN(h.created_at) FILTER (WHERE h.to_status = 'DRIVER_ARRIVED') AS arrived_at,
                BOOL_OR(h.to_status = 'CANCELLED' AND h.actor_role = 'driver') AS cancelled_by_driver
           FROM orders o
           LEFT JOIN order_status_history h ON h.order_id = o.id
          WHERE o.created_at >= $1 AND o.created_at < $2 AND o.driver_id IS NOT NULL
          GROUP BY o.id
       )
       SELECT d.id, u.public_id, u.name,
              COUNT(so.id) AS assigned_orders,
              COUNT(so.id) FILTER (WHERE so.status IN ('COMPLETED', 'DELIVERED')) AS completed_orders,
              COUNT(so.id) FILTER (WHERE so.cancelled_by_driver) AS driver_cancellations,
              COUNT(so.id) FILTER (WHERE so.accepted_at IS NOT NULL AND so.arrived_at IS NOT NULL) AS pickup_samples,
              COUNT(so.id) FILTER (WHERE so.accepted_at IS NOT NULL AND so.arrived_at <= so.accepted_at + INTERVAL '15 minutes') AS on_time_pickups,
              MAX(rating_summary.average_rating) AS average_rating,
              MAX(rating_summary.rating_count) AS rating_count
         FROM drivers d JOIN users u ON u.id = d.user_id
         JOIN scoped_orders so ON so.driver_id = d.id
         LEFT JOIN LATERAL (
           SELECT ROUND(AVG(r.rating)::numeric, 2) AS average_rating, COUNT(*) AS rating_count
             FROM scoped_orders rated_order
             JOIN order_ratings r ON r.order_id = rated_order.id AND r.rated_user_id = u.id
            WHERE rated_order.driver_id = d.id
         ) rating_summary ON TRUE
        WHERE u.account_status = 'ACTIVE'
        GROUP BY d.id, u.id
        ORDER BY u.name`,
      [start, end],
    );
    alternatives = rows.map((row) => {
      const assigned = Number(row.assigned_orders);
      return {
        id: String(row.id), name: row.name, publicId: row.public_id,
        values: {
          rating: row.average_rating == null ? null : Number(row.average_rating),
          completedOrders: Number(row.completed_orders),
          completionRate: percentage(Number(row.completed_orders), assigned),
          onTimePickupRate: percentage(Number(row.on_time_pickups), Number(row.pickup_samples)),
          cancellationRate: percentage(Number(row.driver_cancellations), assigned),
        },
        sample: { assignedOrders: assigned, pickupSamples: Number(row.pickup_samples), ratingCount: Number(row.rating_count ?? 0) },
      };
    });
  } else {
    const [rows] = await db.query(
      `WITH scoped_orders AS (
         SELECT o.id, o.customer_id, o.status,
                BOOL_OR(h.to_status = 'CANCELLED' AND h.actor_role = 'customer') AS cancelled_by_customer
           FROM orders o LEFT JOIN order_status_history h ON h.order_id = o.id
          WHERE o.created_at >= $1 AND o.created_at < $2
          GROUP BY o.id
       )
       SELECT u.id, u.public_id, u.name,
              COUNT(so.id) AS order_frequency,
              COUNT(so.id) FILTER (WHERE so.status IN ('COMPLETED', 'DELIVERED')) AS completed_orders,
              COUNT(so.id) FILTER (WHERE so.cancelled_by_customer) AS customer_cancellations,
              COALESCE(SUM(paid.amount), 0) AS paid_amount,
              MAX(rating_summary.average_rating) AS average_rating,
              MAX(rating_summary.rating_count) AS rating_count
         FROM users u JOIN scoped_orders so ON so.customer_id = u.id
         LEFT JOIN LATERAL (
           SELECT SUM(p.amount) AS amount FROM payments p
            WHERE p.order_id = so.id AND p.status = 'PAID'
         ) paid ON TRUE
         LEFT JOIN LATERAL (
           SELECT ROUND(AVG(r.rating)::numeric, 2) AS average_rating, COUNT(*) AS rating_count
             FROM scoped_orders rated_order
             JOIN order_ratings r ON r.order_id = rated_order.id AND r.rated_user_id = u.id
            WHERE rated_order.customer_id = u.id
         ) rating_summary ON TRUE
        WHERE u.role = 'customer' AND u.account_status = 'ACTIVE'
        GROUP BY u.id
        ORDER BY u.name`,
      [start, end],
    );
    alternatives = rows.map((row) => {
      const frequency = Number(row.order_frequency);
      return {
        id: String(row.id), name: row.name, publicId: row.public_id,
        values: {
          rating: row.average_rating == null ? null : Number(row.average_rating),
          completedOrders: Number(row.completed_orders),
          paidAmount: Number(row.paid_amount),
          orderFrequency: frequency,
          cancellationRate: percentage(Number(row.customer_cancellations), frequency),
        },
        sample: { orderFrequency: frequency, ratingCount: Number(row.rating_count ?? 0) },
      };
    });
  }

  const simulationEnabled = !req.app?.locals?.config?.isProduction &&
    req.app?.locals?.config?.runtime?.allowLocalPaymentMock === true;
  let simulatedRatingCount = 0;
  if (simulationEnabled) {
    alternatives = alternatives.map((item) => {
      if (item.values.rating != null) {
        item.sample.ratingSource = 'recorded';
        return item;
      }
      simulatedRatingCount += 1;
      return {
        ...item,
        values: { ...item.values, rating: localSimulationRating(item.id) },
        sample: { ...item.sample, ratingSource: 'simulation' },
      };
    });
  }
  const missingCriteria = criteria.filter((criterion) =>
    alternatives.some((item) => item.values[criterion.key] == null),
  ).map((criterion) => criterion.key);
  const rankingCriteria = missingCriteria.length === 0 ? criteria : [];
  const rankings = alternatives.length > 0 && rankingCriteria.length > 0 ? calculateSaw(alternatives, rankingCriteria) : [];
  return {
    data: {
      role,
      period: { from: start, to: end },
      method: 'SAW',
      ready: alternatives.length > 0 && missingCriteria.length === 0,
      missingCriteria,
      criteria,
      rankingCriteria,
      simulatedRatingCount,
      alternatives,
      rankings,
      note: simulatedRatingCount > 0 && missingCriteria.length === 0
        ? `${simulatedRatingCount} rating simulasi dibuat untuk SPK lokal. Nilai ini stabil untuk setiap kandidat dan tidak disimpan sebagai rating pengguna.`
        : missingCriteria.length
          ? `Peringkat ditahan karena kriteria ${missingCriteria.join(', ')} belum tersedia untuk seluruh kandidat. Data yang hilang tidak dibuat atau diasumsikan.`
        : alternatives.length === 0
          ? 'Tidak ada kandidat dengan pesanan pada periode ini.'
          : null,
    },
  };
}

export async function getAdminDashboard({ db, req }) {
  const { from, to } = req.validated?.query ?? {};
  const start = from ?? new Date(new Date().setHours(0, 0, 0, 0)).toISOString();
  const end = to ?? new Date().toISOString();
  const [[summaryRows], [statusRows], [serviceRows]] = await Promise.all([
    db.query(
      `SELECT COUNT(*) AS total_orders,
              COUNT(*) FILTER (WHERE status IN ('CREATED', 'SEARCHING', 'ACCEPTED', 'DRIVER_EN_ROUTE', 'IN_TRIP')) AS active_orders,
              (SELECT COUNT(*) FROM order_status_history
                WHERE to_status = 'COMPLETED' AND created_at >= $1 AND created_at < $2) AS completed_period,
              (SELECT COUNT(*) FROM users WHERE role = 'customer') AS total_customers,
              (SELECT COUNT(*) FROM drivers WHERE verification_status = 'APPROVED') AS approved_drivers,
              (SELECT COUNT(*) FROM drivers WHERE availability_status = 'ONLINE') AS online_drivers,
              (SELECT COUNT(*) FROM drivers WHERE verification_status = 'PENDING') AS pending_verifications,
              (SELECT COUNT(*) FROM payments WHERE method = 'CASH' AND status IN ('PENDING', 'UNPAID')) AS cash_pending
         FROM orders WHERE created_at >= $1 AND created_at < $2`,
      [start, end]
    ),
    db.query(
      `SELECT status, COUNT(*) AS total
         FROM orders WHERE created_at >= $1 AND created_at < $2
        GROUP BY status
        ORDER BY status`, [start, end]
    ),
    db.query(
      `SELECT service_code AS "serviceCode", COUNT(*) AS total
         FROM orders WHERE created_at >= $1 AND created_at < $2
        GROUP BY service_code
        ORDER BY service_code`, [start, end]
    ),
  ]);

  const summary = summaryRows[0] ?? {};
  return {
    data: {
      totalOrders: Number(summary.total_orders ?? 0),
      activeOrders: Number(summary.active_orders ?? 0),
      completedToday: Number(summary.completed_period ?? 0),
      totalCustomers: Number(summary.total_customers ?? 0),
      approvedDrivers: Number(summary.approved_drivers ?? 0),
      onlineDrivers: Number(summary.online_drivers ?? 0),
      pendingVerifications: Number(summary.pending_verifications ?? 0),
      cashPending: Number(summary.cash_pending ?? 0),
      period: { from: start, to: end },
      byStatus: statusRows.map((row) => ({
        status: row.status,
        total: Number(row.total),
      })),
      byService: serviceRows.map((row) => ({
        serviceCode: row.serviceCode,
        total: Number(row.total),
      })),
    },
  };
}

export async function listAdminUsers({ db, req }) {
  const { page = 1, limit = 20, status, role, search } = req.validated?.query ?? {};
  const clauses = [];
  const params = [];
  for (const [column, value] of [['account_status', status], ['role', role]]) {
    if (value) { params.push(value); clauses.push(`${column} = $${params.length}`); }
  }
  if (search) {
    params.push(`%${search.trim()}%`);
    clauses.push(`(name ILIKE $${params.length} OR email ILIKE $${params.length} OR phone ILIKE $${params.length} OR public_id::text ILIKE $${params.length})`);
  }
  const where = clauses.length ? `WHERE ${clauses.join(' AND ')}` : '';
  const [[counts], [rows]] = await Promise.all([
    db.query(`SELECT COUNT(*) AS total FROM users ${where}`, params),
    db.query(`SELECT id, public_id, name, email, phone, role, account_status, created_at
      FROM users ${where} ORDER BY created_at DESC, id DESC LIMIT $${params.length + 1} OFFSET $${params.length + 2}`,
    [...params, limit, (page - 1) * limit]),
  ]);
  return { data: rows.map((row) => ({ id: String(row.id), publicId: row.public_id, name: row.name, email: row.email, phone: row.phone, role: row.role, accountStatus: row.account_status, createdAt: row.created_at })), meta: { page, limit, total: Number(counts[0]?.total ?? 0) } };
}

export async function getAdminUserDetail({ db, req }) {
  const [[users], [orders]] = await Promise.all([
    db.query(`SELECT id, public_id, name, email, phone, role, account_status, created_at, updated_at FROM users WHERE id = $1`, [req.params.id]),
    db.query(`SELECT public_id, service_code, status, created_at FROM orders WHERE customer_id = $1 ORDER BY created_at DESC LIMIT 20`, [req.params.id]),
  ]);
  if (!users[0]) throw new AppError(404, 'USER_NOT_FOUND', 'Pengguna tidak ditemukan.');
  const user = users[0];
  return { data: { id: String(user.id), publicId: user.public_id, name: user.name, email: user.email, phone: user.phone, role: user.role, accountStatus: user.account_status, createdAt: user.created_at, updatedAt: user.updated_at, recentOrders: orders.map((row) => ({ publicId: row.public_id, serviceCode: row.service_code, status: row.status, createdAt: row.created_at })) } };
}

export async function updateAdminUserStatus({ db, req }) {
  const { accountStatus, reason } = req.body;
  const result = await db.withTransaction(async (connection) => {
    const [[user]] = await connection.execute(`UPDATE users SET account_status = $1 WHERE id = $2 RETURNING id, account_status`, [accountStatus, req.params.id]);
    if (!user) throw new AppError(404, 'USER_NOT_FOUND', 'Pengguna tidak ditemukan.');
    const [[actors]] = await connection.execute(`SELECT id FROM users WHERE public_id = $1`, [req.auth.userId]);
    await connection.execute(`INSERT INTO audit_logs (actor_id, actor_role, action, target_type, target_id, metadata) VALUES ($1, 'admin', 'USER_STATUS_UPDATED', 'user', $2, $3)`, [actors[0]?.id ?? null, String(user.id), JSON.stringify({ accountStatus, reason })]);
    return user;
  });
  return { data: { id: String(result.id), accountStatus: result.account_status } };
}

export async function listAdminDrivers({ db, req }) {
  const { page = 1, limit = 20, status, verificationStatus, availabilityStatus, search } = req.validated?.query ?? {};
  const clauses = [];
  const params = [];
  const verification = verificationStatus ?? status;
  if (verification) { params.push(verification); clauses.push(`d.verification_status = $${params.length}`); }
  if (availabilityStatus) { params.push(availabilityStatus); clauses.push(`d.availability_status = $${params.length}`); }
  if (search) { params.push(`%${search.trim()}%`); clauses.push(`(u.name ILIKE $${params.length} OR u.phone ILIKE $${params.length} OR u.email ILIKE $${params.length} OR u.public_id::text ILIKE $${params.length})`); }
  const where = clauses.length ? `WHERE ${clauses.join(' AND ')}` : '';
  const [[counts], [rows]] = await Promise.all([
    db.query(`SELECT COUNT(*) AS total FROM drivers d JOIN users u ON u.id = d.user_id ${where}`, params),
    db.query(`SELECT d.id, d.user_id, d.verification_status, d.availability_status, d.created_at, u.public_id, u.name, u.email, u.phone,
      (SELECT COUNT(*) FROM driver_documents dd WHERE dd.driver_id = d.id) AS document_count
      FROM drivers d JOIN users u ON u.id = d.user_id ${where} ORDER BY d.created_at DESC LIMIT $${params.length + 1} OFFSET $${params.length + 2}`,
    [...params, limit, (page - 1) * limit]),
  ]);
  return { data: rows.map((row) => ({ id: String(row.id), userId: String(row.user_id), publicId: row.public_id, name: row.name, email: row.email, phone: row.phone, verificationStatus: row.verification_status, availabilityStatus: row.availability_status, documentCount: Number(row.document_count), createdAt: row.created_at })), meta: { page, limit, total: Number(counts[0]?.total ?? 0) } };
}

export async function listAdminDriverVerifications({ db, req }) {
  const { page = 1, limit = 20, status = 'PENDING', search } = req.validated?.query ?? {};
  const params = [status];
  const clauses = ['d.verification_status = $1'];
  if (search?.trim()) {
    params.push(`%${search.trim()}%`);
    clauses.push(`(u.name ILIKE $${params.length} OR u.phone ILIKE $${params.length} OR u.public_id::text ILIKE $${params.length})`);
  }
  const where = clauses.join(' AND ');
  const [[counts], [rows]] = await Promise.all([
    db.query(`SELECT COUNT(*) AS total FROM drivers d JOIN users u ON u.id = d.user_id WHERE ${where}`, params),
    db.query(`SELECT d.id, d.verification_status, d.created_at, u.public_id, u.name, u.phone,
      COUNT(dd.id) AS document_count,
      COUNT(dd.id) FILTER (WHERE dd.status IN ('PENDING', 'APPROVED') AND dd.storage_ref IS NOT NULL) AS uploaded_document_count
      FROM drivers d JOIN users u ON u.id = d.user_id LEFT JOIN driver_documents dd ON dd.driver_id = d.id
      WHERE ${where} GROUP BY d.id, u.id ORDER BY d.created_at ASC LIMIT $${params.length + 1} OFFSET $${params.length + 2}`,
    [...params, limit, (page - 1) * limit]),
  ]);
  return { data: rows.map((row) => ({ id: String(row.id), publicId: row.public_id, name: row.name, phone: row.phone, verificationStatus: row.verification_status, documentCount: Number(row.document_count), uploadedDocumentCount: Number(row.uploaded_document_count), createdAt: row.created_at })), meta: { page, limit, total: Number(counts[0]?.total ?? 0) } };
}

export async function getAdminDriverDetail({ db, req, storage }) {
  const [[rows], [documents], [vehicles]] = await Promise.all([
    db.query(`SELECT d.id, d.user_id, d.verification_status, d.availability_status, d.created_at, u.public_id, u.name, u.email, u.phone FROM drivers d JOIN users u ON u.id = d.user_id WHERE d.id = $1`, [req.params.id]),
    db.query(`SELECT id, document_type, status, review_note, storage_ref, (storage_ref IS NOT NULL) AS has_private_file, created_at FROM driver_documents WHERE driver_id = $1 ORDER BY document_type`, [req.params.id]),
    db.query(`SELECT id, vehicle_type, brand_model, plate_number, stnk_number, is_primary, created_at FROM vehicles WHERE driver_id = $1 ORDER BY is_primary DESC, id`, [req.params.id]),
  ]);
  if (!rows[0]) throw new AppError(404, 'DRIVER_NOT_FOUND', 'Driver tidak ditemukan.');
  const driver = rows[0];
  const documentItems = await Promise.all(documents.map(async (row) => ({
    id: String(row.id), documentType: row.document_type, status: row.status,
    reviewNote: row.review_note,
    hasPrivateFile: Boolean(row.has_private_file) && await storage.hasPrivateObject(row.storage_ref),
    createdAt: row.created_at,
  })));
  return { data: { id: String(driver.id), userId: String(driver.user_id), publicId: driver.public_id, name: driver.name, email: driver.email, phone: driver.phone, verificationStatus: driver.verification_status, availabilityStatus: driver.availability_status, createdAt: driver.created_at, documents: documentItems, vehicles: vehicles.map((row) => ({ id: String(row.id), vehicleType: row.vehicle_type, brandModel: row.brand_model, plateNumber: row.plate_number, stnkNumber: row.stnk_number, isPrimary: row.is_primary, createdAt: row.created_at })) } };
}

export async function decideAdminDriverVerification({ db, req, storage }) {
  const { decision, reason } = req.body;
  return db.withTransaction(async (connection) => {
    const [[driver]] = await connection.execute(`SELECT id, verification_status FROM drivers WHERE id = $1 FOR UPDATE`, [req.params.id]);
    if (!driver) throw new AppError(404, 'DRIVER_NOT_FOUND', 'Driver tidak ditemukan.');
    const [documents] = await connection.execute(`SELECT document_type, storage_ref FROM driver_documents WHERE driver_id = $1`, [driver.id]);
    const uploadedTypes = new Set();
    for (const document of documents) {
      if (document.storage_ref && await storage.hasPrivateObject(document.storage_ref)) uploadedTypes.add(document.document_type);
    }
    if (decision === 'APPROVED' && ['KTP', 'SIM', 'STNK'].some((type) => !uploadedTypes.has(type))) {
      throw new AppError(409, 'DOCUMENTS_NOT_READY', 'Persetujuan memerlukan KTP, SIM, dan STNK terunggah serta lolos pemeriksaan.');
    }
    await connection.execute(`UPDATE drivers SET verification_status = $1 WHERE id = $2`, [decision, driver.id]);
    await connection.execute(`UPDATE driver_documents SET status = $1, review_note = $2 WHERE driver_id = $3`, [decision === 'APPROVED' ? 'APPROVED' : 'CHANGES_REQUESTED', reason ?? null, driver.id]);
    const [[actors]] = await connection.execute(`SELECT id FROM users WHERE public_id = $1`, [req.auth.userId]);
    await connection.execute(`INSERT INTO audit_logs (actor_id, actor_role, action, target_type, target_id, metadata) VALUES ($1, 'admin', 'DRIVER_VERIFICATION_DECIDED', 'driver', $2, $3)`, [actors[0]?.id ?? null, String(driver.id), JSON.stringify({ decision, reason: reason ?? null })]);
    return { data: { driverId: String(driver.id), verificationStatus: decision } };
  }).then((result) => result);
}

export async function getAdminOrderDetail({ db, req }) {
  const [[orders], [history], [locations]] = await Promise.all([
    db.query(`SELECT o.*, p.status AS payment_status, p.method AS payment_method, p.amount, cu.name AS customer_name, du.name AS driver_name
      FROM orders o LEFT JOIN payments p ON p.order_id = o.id LEFT JOIN users cu ON cu.id = o.customer_id
      LEFT JOIN drivers d ON d.id = o.driver_id LEFT JOIN users du ON du.id = d.user_id WHERE o.id = $1`, [req.params.id]),
    db.query(`SELECT from_status AS "fromStatus", to_status AS "toStatus", actor_role AS "actorRole", note, created_at AS "createdAt" FROM order_status_history WHERE order_id = $1 ORDER BY created_at`, [req.params.id]),
    db.query(`SELECT dl.latitude, dl.longitude, dl.accuracy, dl.heading, dl.recorded_at, d.id AS driver_id
      FROM orders o JOIN drivers d ON d.id = o.driver_id LEFT JOIN LATERAL
      (SELECT latitude, longitude, accuracy, heading, recorded_at FROM driver_locations
        WHERE driver_id = d.id AND order_id = o.id AND recorded_at >= NOW() - INTERVAL '90 seconds'
        ORDER BY recorded_at DESC LIMIT 1) dl ON true
      WHERE o.id = $1`, [req.params.id]),
  ]);
  if (!orders[0]) throw new AppError(404, 'ORDER_NOT_FOUND', 'Pesanan tidak ditemukan.');
  const order = orders[0];
  return { data: { id: String(order.id), publicId: order.public_id, serviceCode: order.service_code, status: order.status, version: order.version, driverId: order.driver_id == null ? null : String(order.driver_id), customerName: order.customer_name, driverName: order.driver_name, pickup: { lat: order.pickup_lat, lng: order.pickup_lng }, dropoff: { lat: order.dropoff_lat, lng: order.dropoff_lng }, fareSnapshot: order.fare_snapshot, payment: { status: order.payment_status, method: order.payment_method, amount: order.amount }, createdAt: order.created_at, history, driverLocation: locations[0]?.latitude == null ? null : { latitude: locations[0].latitude, longitude: locations[0].longitude, accuracy: locations[0].accuracy, heading: locations[0].heading, recordedAt: locations[0].recorded_at } } };
}

const FOOD_ADMIN_TRANSITIONS = Object.freeze({
  CREATED: Object.freeze({ next: 'MERCHANT_ACCEPTED', label: 'Pesanan diterima Admin' }),
  MERCHANT_ACCEPTED: Object.freeze({ next: 'PREPARING', label: 'Persiapan dimulai Admin' }),
  PREPARING: Object.freeze({ next: 'READY_FOR_PICKUP', label: 'Pesanan siap diambil Driver' }),
});

export async function advanceAdminFoodOrder({ db, req }) {
  const config = req.app?.locals?.config;
  const { version } = req.validated.body;
  const orderId = Number(req.params.id);
  const result = await db.withTransaction(async (connection) => {
    const [[actors]] = await connection.execute(
      `SELECT id FROM users WHERE public_id = $1 AND role = 'admin' LIMIT 1`,
      [req.auth.userId],
    );
    const actorId = actors[0]?.id;
    if (!actorId) throw new AppError(403, 'FORBIDDEN', 'Akun Admin tidak ditemukan.');
    const [[order]] = await connection.execute(
      `SELECT id, customer_id, service_code, status, version
         FROM orders WHERE id = $1 FOR UPDATE`,
      [orderId],
    );
    if (!order) throw new AppError(404, 'ORDER_NOT_FOUND', 'Pesanan tidak ditemukan.');
    if (order.service_code !== 'FOOD') {
      throw new AppError(422, 'ORDER_SERVICE_MISMATCH', 'Aksi ini hanya berlaku untuk pesanan Makanan.');
    }
    assertServiceReleased(config, order.service_code, 'Pembaruan pesanan Makanan');
    if (order.version !== version) {
      throw new AppError(409, 'VERSION_CONFLICT', 'Status pesanan sudah berubah. Muat ulang sebelum melanjutkan.', [
        { currentVersion: order.version },
      ]);
    }
    const transition = FOOD_ADMIN_TRANSITIONS[order.status];
    if (!transition) {
      throw new AppError(409, 'INVALID_ORDER_TRANSITION', 'Pesanan Makanan tidak dapat dilanjutkan dari status saat ini.');
    }
    const [[updated]] = await connection.execute(
      `UPDATE orders SET status = $1, version = version + 1
        WHERE id = $2 AND version = $3
        RETURNING id, status, version`,
      [transition.next, order.id, version],
    );
    if (!updated) {
      throw new AppError(409, 'VERSION_CONFLICT', 'Status pesanan sudah berubah. Muat ulang sebelum melanjutkan.');
    }
    await connection.execute(
      `INSERT INTO order_status_history (order_id, from_status, to_status, actor_role, note)
       VALUES ($1, $2, $3, 'admin', $4)`,
      [order.id, order.status, transition.next, transition.label],
    );
    await connection.execute(
      `INSERT INTO audit_logs (actor_id, actor_role, action, target_type, target_id, metadata)
       VALUES ($1, 'admin', 'FOOD_ORDER_STATUS_UPDATED', 'order', $2, $3::jsonb)`,
      [actorId, String(order.id), JSON.stringify({ fromStatus: order.status, toStatus: transition.next })],
    );
    const notice = transition.next === 'MERCHANT_ACCEPTED'
      ? ['Pesanan diterima', 'Admin telah menerima pesanan Makanan Anda.']
      : transition.next === 'PREPARING'
        ? ['Pesanan sedang disiapkan', 'Persiapan pesanan Makanan Anda telah dimulai.']
        : ['Pesanan siap diambil', 'Pesanan Makanan Anda siap diambil Driver.'];
    await connection.execute(
      `INSERT INTO notifications (user_id, type, title, body, payload)
       VALUES ($1, 'ORDER_STATUS', $2, $3, $4::jsonb)`,
      [order.customer_id, notice[0], notice[1], JSON.stringify({ orderId: String(order.id), status: transition.next })],
    );
    return updated;
  });
  return {
    data: { orderId: String(result.id), status: result.status, version: result.version },
  };
}

export async function getAdminReports({ db, req }) {
  const { from, to } = req.validated.query;
  const [[summary], [services], [payments], [statuses]] = await Promise.all([
    db.query(`SELECT COUNT(*) AS orders, COUNT(*) FILTER (WHERE status = 'COMPLETED') AS completed, COUNT(*) FILTER (WHERE status = 'CANCELLED') AS cancelled FROM orders WHERE created_at >= $1 AND created_at < $2`, [from, to]),
    db.query(`SELECT service_code AS "serviceCode", COUNT(*) AS total FROM orders WHERE created_at >= $1 AND created_at < $2 GROUP BY service_code ORDER BY service_code`, [from, to]),
    db.query(`SELECT COALESCE(method, 'UNKNOWN') AS method, COALESCE(status, 'UNKNOWN') AS status, COUNT(*) AS total, COALESCE(SUM(amount), 0) AS amount FROM payments WHERE created_at >= $1 AND created_at < $2 GROUP BY method, status ORDER BY method, status`, [from, to]),
    db.query(`SELECT status, COUNT(*) AS total FROM orders WHERE created_at >= $1 AND created_at < $2 GROUP BY status ORDER BY status`, [from, to]),
  ]);
  return { data: { from, to, summary: { orders: Number(summary[0]?.orders ?? 0), completed: Number(summary[0]?.completed ?? 0), cancelled: Number(summary[0]?.cancelled ?? 0) }, byService: services, byPayment: payments, byStatus: statuses } };
}

export async function listAdminPayments({ db, req }) {
  const { page = 1, limit = 20, status } = req.validated?.query ?? {};
  const params = [];
  const where = status ? (params.push(status), `WHERE p.status = $1 AND p.method = 'CASH'`) : `WHERE p.method = 'CASH'`;
  const [[counts], [rows]] = await Promise.all([
    db.query(`SELECT COUNT(*) AS total FROM payments p ${where}`, params),
    db.query(`SELECT p.id, p.order_id, o.public_id, p.method, p.status, p.amount, p.confirmed_at, p.created_at, u.name AS customer_name, du.name AS driver_name FROM payments p JOIN orders o ON o.id = p.order_id LEFT JOIN users u ON u.id = o.customer_id LEFT JOIN drivers d ON d.id = o.driver_id LEFT JOIN users du ON du.id = d.user_id ${where} ORDER BY p.created_at DESC LIMIT $${params.length + 1} OFFSET $${params.length + 2}`, [...params, limit, (page - 1) * limit]),
  ]);
  return { data: rows.map((row) => ({ id: String(row.id), orderId: String(row.order_id), publicId: row.public_id, method: row.method, status: row.status, amount: row.amount, confirmedAt: row.confirmed_at, createdAt: row.created_at, customerName: row.customer_name, driverName: row.driver_name })), meta: { page, limit, total: Number(counts[0]?.total ?? 0) } };
}

export async function listAdminComplaints({ db, req }) {
  const { page = 1, limit = 20, status } = req.validated?.query ?? {};
  const params = [];
  const where = status ? (params.push(status), `WHERE c.status = $1`) : '';
  const [[counts], [rows]] = await Promise.all([
    db.query(`SELECT COUNT(*) AS total FROM complaints c ${where}`, params),
    db.query(`SELECT c.id, c.order_id, o.public_id, u.name AS complainant_name, u.role AS complainant_role,
                    c.subject, c.body, c.status, c.resolution_note, c.assigned_admin_id,
                    owner.name AS assigned_admin_name, owner.public_id AS assigned_admin_public_id,
                    c.created_at, c.updated_at
      FROM complaints c LEFT JOIN orders o ON o.id = c.order_id JOIN users u ON u.id = c.complainant_id
      LEFT JOIN users owner ON owner.id = c.assigned_admin_id ${where}
      ORDER BY c.created_at DESC LIMIT $${params.length + 1} OFFSET $${params.length + 2}`,
    [...params, limit, (page - 1) * limit]),
  ]);
  return { data: rows.map((row) => ({ id: String(row.id), orderId: row.order_id == null ? null : String(row.order_id), publicId: row.public_id, complainantName: row.complainant_name, complainantRole: row.complainant_role, subject: row.subject, body: row.body, status: row.status, resolutionNote: row.resolution_note, assignedAdmin: row.assigned_admin_id == null ? null : { id: String(row.assigned_admin_public_id), name: row.assigned_admin_name }, createdAt: row.created_at, updatedAt: row.updated_at })), meta: { page, limit, total: Number(counts[0]?.total ?? 0) } };
}

export async function updateAdminComplaint({ db, req }) {
  const { status, resolutionNote, assignedToMe } = req.body;
  return db.withTransaction(async (connection) => {
    const [[complaint]] = await connection.execute(
      `SELECT id, complainant_id, status, resolution_note, assigned_admin_id
         FROM complaints WHERE id = $1 FOR UPDATE`,
      [req.params.id]
    );
    if (!complaint) throw new AppError(404, 'COMPLAINT_NOT_FOUND', 'Keluhan tidak ditemukan.');
    const [[actor]] = await connection.execute(`SELECT id FROM users WHERE public_id = $1 AND role = 'admin'`, [req.auth.userId]);
    if (!actor) throw new AppError(403, 'ADMIN_ACCOUNT_NOT_FOUND', 'Akun Admin tidak ditemukan.');
    const nextStatus = status ?? complaint.status;
    const note = resolutionNote === undefined ? complaint.resolution_note : resolutionNote?.trim() || null;
    const ownerId = assignedToMe === true ? actor.id : assignedToMe === false ? null : complaint.assigned_admin_id;
    const [[updated]] = await connection.execute(
      `UPDATE complaints
          SET status = $1, resolution_note = $2, assigned_admin_id = $3, updated_at = NOW()
        WHERE id = $4
        RETURNING id, status, resolution_note, assigned_admin_id, updated_at`,
      [nextStatus, note, ownerId, complaint.id]
    );
    const changed = complaint.status !== updated.status || complaint.resolution_note !== updated.resolution_note || String(complaint.assigned_admin_id ?? '') !== String(ownerId ?? '');
    if (changed) await connection.execute(`INSERT INTO audit_logs (actor_id, actor_role, action, target_type, target_id, metadata) VALUES ($1, 'admin', 'COMPLAINT_CASE_UPDATED', 'complaint', $2, $3)`, [actor.id, String(updated.id), JSON.stringify({ previousStatus: complaint.status, status: updated.status, assignedAdminId: ownerId, resolutionNote: note })]);
    if (complaint.status !== updated.status || complaint.resolution_note !== updated.resolution_note) {
      await connection.execute(
        `INSERT INTO notifications (user_id, type, title, body, payload)
         VALUES ($1, 'COMPLAINT_UPDATE', 'Pembaruan keluhan', $2, $3::jsonb)`,
        [complaint.complainant_id, `Status tiket #${updated.id}: ${updated.status}.`, JSON.stringify({ complaintId: String(updated.id), status: updated.status, resolutionNote: updated.resolution_note })]
      );
    }
    return { data: { id: String(updated.id), status: updated.status, resolutionNote: updated.resolution_note, assignedAdminId: updated.assigned_admin_id == null ? null : String(updated.assigned_admin_id), updatedAt: updated.updated_at } };
  });
}

export async function listAdminNotifications({ db, req }) {
  const { page = 1, limit = 50 } = req.validated?.query ?? {};
  const [[users]] = await db.query(`SELECT id FROM users WHERE public_id = $1 AND role = 'admin'`, [req.auth.userId]);
  if (!users[0]) return { data: [], meta: { page, limit, total: 0 } };
  const userId = users[0].id;
  const [[counts], [rows]] = await Promise.all([
    db.query(`SELECT COUNT(*) AS total FROM notifications WHERE user_id = $1`, [userId]),
    db.query(`SELECT id, type, title, body, payload, read_at, created_at FROM notifications WHERE user_id = $1 ORDER BY created_at DESC LIMIT $2 OFFSET $3`, [userId, limit, (page - 1) * limit]),
  ]);
  return { data: rows.map((row) => ({ id: String(row.id), type: row.type, title: row.title, body: row.body, payload: row.payload, readAt: row.read_at, createdAt: row.created_at })), meta: { page, limit, total: Number(counts[0]?.total ?? 0) } };
}

export async function getAdminServices({ db, req }) {
  const { data } = await listServices({ db, req });
  return { data };
}

export async function listAdminMerchants({ db }) {
  const [rows] = await db.query(`SELECT m.id, m.name, m.latitude, m.longitude, m.is_active_for_new_orders, m.created_at, COUNT(mi.id) AS menu_count FROM merchants m LEFT JOIN menu_items mi ON mi.merchant_id = m.id GROUP BY m.id ORDER BY m.name`);
  return { data: rows.map((row) => ({ id: String(row.id), name: row.name, latitude: row.latitude == null ? null : Number(row.latitude), longitude: row.longitude == null ? null : Number(row.longitude), isActive: row.is_active_for_new_orders, menuCount: Number(row.menu_count), createdAt: row.created_at })) };
}

export async function createAdminMerchant({ db, req }) {
  const [rows] = await db.query(`INSERT INTO merchants (name, latitude, longitude) VALUES ($1, $2, $3) RETURNING id, name, latitude, longitude, is_active_for_new_orders, created_at`, [req.body.name.trim(), req.body.latitude ?? null, req.body.longitude ?? null]);
  const row = rows[0];
  return { status: 201, data: { id: String(row.id), name: row.name, latitude: row.latitude == null ? null : Number(row.latitude), longitude: row.longitude == null ? null : Number(row.longitude), isActive: row.is_active_for_new_orders, createdAt: row.created_at } };
}

export async function updateAdminMerchant({ db, req }) {
  const [rows] = await db.query(`UPDATE merchants SET is_active_for_new_orders = COALESCE($1, is_active_for_new_orders), latitude = COALESCE($2, latitude), longitude = COALESCE($3, longitude) WHERE id = $4 RETURNING id, name, latitude, longitude, is_active_for_new_orders`, [req.body.isActive ?? null, req.body.latitude ?? null, req.body.longitude ?? null, req.params.id]);
  if (!rows[0]) throw new AppError(404, 'MERCHANT_NOT_FOUND', 'Merchant tidak ditemukan.');
  return { data: { id: String(rows[0].id), name: rows[0].name, latitude: rows[0].latitude == null ? null : Number(rows[0].latitude), longitude: rows[0].longitude == null ? null : Number(rows[0].longitude), isActive: rows[0].is_active_for_new_orders } };
}

export async function listAdminMenus({ db, req }) {
  const { merchantId } = req.validated?.query ?? {};
  const params = []; const where = merchantId ? (params.push(merchantId), 'WHERE mi.merchant_id = $1') : '';
  const [rows] = await db.query(`SELECT mi.id, mi.merchant_id, m.name AS merchant_name, mi.name, mi.price, mi.is_available FROM menu_items mi JOIN merchants m ON m.id = mi.merchant_id ${where} ORDER BY m.name, mi.name`, params);
  return { data: rows.map((row) => ({ id: String(row.id), merchantId: String(row.merchant_id), merchantName: row.merchant_name, name: row.name, price: row.price, isAvailable: row.is_available })) };
}

export async function createAdminMenu({ db, req }) {
  const [rows] = await db.query(`INSERT INTO menu_items (merchant_id, name, price, is_available) VALUES ($1, $2, $3, $4) RETURNING id, merchant_id, name, price, is_available`, [req.body.merchantId, req.body.name.trim(), req.body.price, req.body.isAvailable ?? false]);
  const row = rows[0];
  return { status: 201, data: { id: String(row.id), merchantId: String(row.merchant_id), name: row.name, price: row.price, isAvailable: row.is_available } };
}

export async function updateAdminMenu({ db, req }) {
  const { isAvailable, price } = req.body;
  const [rows] = await db.query(`UPDATE menu_items SET is_available = COALESCE($1, is_available), price = COALESCE($2, price) WHERE id = $3 RETURNING id, merchant_id, name, price, is_available`, [isAvailable ?? null, price ?? null, req.params.id]);
  if (!rows[0]) throw new AppError(404, 'MENU_ITEM_NOT_FOUND', 'Menu tidak ditemukan.');
  const row = rows[0];
  return { data: { id: String(row.id), merchantId: String(row.merchant_id), name: row.name, price: row.price, isAvailable: row.is_available } };
}

export async function listAdminPromotions({ db }) {
  const [rows] = await db.query(`SELECT p.id, p.code, p.title, p.terms, p.starts_at, p.ends_at, p.is_active,
      p.discount_type, p.discount_value, p.minimum_order, p.usage_limit, p.service_codes,
      COUNT(r.id) FILTER (WHERE r.status IN ('RESERVED', 'CAPTURED'))::int AS used_count
      FROM promos p LEFT JOIN promo_redemptions r ON r.promo_id = p.id
      GROUP BY p.id ORDER BY p.created_at DESC`);
  return { data: rows.map((row) => ({ id: String(row.id), code: row.code, title: row.title, terms: row.terms, startsAt: row.starts_at, endsAt: row.ends_at, isActive: row.is_active, discountType: row.discount_type, discountValue: row.discount_value, minimumOrder: row.minimum_order, usageLimit: row.usage_limit, serviceCodes: row.service_codes, usedCount: Number(row.used_count), createdAt: row.created_at })) };
}

export async function createAdminPromotion({ db, req }) {
  const [rows] = await db.query(`INSERT INTO promos
      (code, title, terms, starts_at, ends_at, is_active, discount_type, discount_value, minimum_order, usage_limit, service_codes)
      VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11)
      RETURNING id, code, title, terms, starts_at, ends_at, is_active, discount_type, discount_value, minimum_order, usage_limit, service_codes, created_at`,
    [req.body.code.trim().toUpperCase(), req.body.title.trim(), req.body.terms.trim(), req.body.startsAt ?? null, req.body.endsAt ?? null, req.body.isActive ?? false, req.body.discountType, req.body.discountValue, req.body.minimumOrder ?? 0, req.body.usageLimit ?? null, req.body.serviceCodes]);
  const row = rows[0];
  return { status: 201, data: { id: String(row.id), code: row.code, title: row.title, terms: row.terms, startsAt: row.starts_at, endsAt: row.ends_at, isActive: row.is_active, discountType: row.discount_type, discountValue: row.discount_value, minimumOrder: row.minimum_order, usageLimit: row.usage_limit, serviceCodes: row.service_codes, createdAt: row.created_at } };
}

export async function updateAdminPromotion({ db, req }) {
  const [rows] = await db.query(`UPDATE promos SET is_active = COALESCE($1, is_active),
      starts_at = CASE WHEN $2 THEN $3::timestamptz ELSE starts_at END,
      ends_at = CASE WHEN $4 THEN $5::timestamptz ELSE ends_at END,
      discount_type = COALESCE($6, discount_type), discount_value = COALESCE($7, discount_value),
      minimum_order = COALESCE($8, minimum_order),
      usage_limit = CASE WHEN $9 THEN $10::integer ELSE usage_limit END,
      service_codes = COALESCE($11::text[], service_codes), code = COALESCE($12, code),
      title = COALESCE($13, title), terms = COALESCE($14, terms)
      WHERE id = $15 RETURNING id, code, title, terms, starts_at, ends_at, is_active, discount_type, discount_value, minimum_order, usage_limit, service_codes`,
    [req.body.isActive ?? null, req.body.startsAt !== undefined, req.body.startsAt ?? null,
      req.body.endsAt !== undefined, req.body.endsAt ?? null, req.body.discountType ?? null,
      req.body.discountValue ?? null, req.body.minimumOrder ?? null, req.body.usageLimit !== undefined,
      req.body.usageLimit ?? null, req.body.serviceCodes ?? null,
      req.body.code?.trim().toUpperCase() ?? null, req.body.title?.trim() ?? null,
      req.body.terms?.trim() ?? null, req.params.id]);
  if (!rows[0]) throw new AppError(404, 'PROMOTION_NOT_FOUND', 'Promo tidak ditemukan.');
  return { data: { id: String(rows[0].id), code: rows[0].code, title: rows[0].title, terms: rows[0].terms, startsAt: rows[0].starts_at, endsAt: rows[0].ends_at, isActive: rows[0].is_active, discountType: rows[0].discount_type, discountValue: rows[0].discount_value, minimumOrder: rows[0].minimum_order, usageLimit: rows[0].usage_limit, serviceCodes: rows[0].service_codes } };
}
