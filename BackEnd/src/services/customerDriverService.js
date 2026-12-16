import { randomUUID } from 'node:crypto';
import { AppError } from '../middlewares/errorHandler.js';
import { DOCUMENT_TYPES } from '../config/constants.js';
import { getDriverRecord, getUserId } from './identity.js';

const PUBLIC_USER_FIELDS =
  'id, public_id, name, phone, email, gender, role, account_status, phone_verified_at, email_verified_at, created_at';

export async function getCustomerProfile({ db, req }) {
  const [rows] = await db.query(
    `SELECT ${PUBLIC_USER_FIELDS} FROM users WHERE public_id = ? LIMIT 1`,
    [req.auth.sub]
  );
  if (!rows[0]) throw new AppError(404, 'USER_NOT_FOUND', 'Profil pelanggan tidak ditemukan.');
  return { data: rows[0] };
}

export async function updateCustomerProfile({ db, req }) {
  const userId = await getUserId(db, req.auth);
  const fields = [];
  const values = [];
  if (req.body.name !== undefined) {
    fields.push('name = ?');
    values.push(req.body.name.trim());
  }
  if (req.body.gender !== undefined) {
    fields.push('gender = ?');
    values.push(req.body.gender);
  }
  if (fields.length === 0) {
    throw new AppError(422, 'NO_PROFILE_CHANGES', 'Tidak ada perubahan profil yang dikirim.');
  }
  await db.query(`UPDATE users SET ${fields.join(', ')} WHERE id = ?`, [...values, userId]);
  return getCustomerProfile({ db, req });
}

export async function getDriverProfile({ db, req }) {
  const userId = await getUserId(db, req.auth);
  const [[user], driver] = await Promise.all([
    db.query(`SELECT ${PUBLIC_USER_FIELDS} FROM users WHERE id = ? LIMIT 1`, [userId]),
    db.query(
      `SELECT d.id, d.verification_status, d.availability_status,
              (SELECT COUNT(*) FROM vehicles v WHERE v.driver_id = d.id) AS vehicle_count
         FROM drivers d WHERE d.user_id = ? LIMIT 1`,
      [userId]
    ),
  ]);
  if (!user[0] || !driver[0]) {
    throw new AppError(404, 'DRIVER_PROFILE_NOT_FOUND', 'Profil driver tidak ditemukan.');
  }
  return { data: { ...user[0], driver: driver[0] } };
}

export async function updateDriverAvailability({ db, req }) {
  const driver = await getDriverRecord(db, req.auth);
  if (req.body.vehicleId) {
    const [vehicles] = await db.query(
      'SELECT id FROM vehicles WHERE id = ? AND driver_id = ? LIMIT 1',
      [req.body.vehicleId, driver.id]
    );
    if (!vehicles[0]) {
      throw new AppError(422, 'VEHICLE_NOT_OWNED', 'Kendaraan tidak terdaftar pada driver ini.');
    }
  }
  if (req.body.availabilityStatus === 'ONLINE') {
    const [vehicles] = await db.query(
      'SELECT COUNT(*) AS total FROM vehicles WHERE driver_id = ?',
      [driver.id]
    );
    if (vehicles[0].total === 0) {
      throw new AppError(
        422,
        'VEHICLE_REQUIRED',
        'Driver harus memiliki kendaraan terdaftar sebelum berstatus ONLINE.'
      );
    }
  }
  await db.query(
    'UPDATE drivers SET availability_status = ? WHERE id = ?',
    [req.body.availabilityStatus, driver.id]
  );
  return { data: { driverId: String(driver.id), availabilityStatus: req.body.availabilityStatus } };
}

export async function createVehicle({ db, req }) {
  const driver = await getDriverRecord(db, req.auth);
  const [result] = await db.query(
    `INSERT INTO vehicles (driver_id, vehicle_type, brand_model, plate_number, stnk_number, is_primary)
     VALUES (?, ?, ?, ?, ?, 0)`,
    [
      driver.id,
      req.body.vehicleType,
      req.body.brandModel.trim(),
      req.body.plateNumber.trim().toUpperCase(),
      req.body.stnkNumber.trim().toUpperCase(),
    ]
  );
  return { status: 201, data: { vehicleId: String(result.insertId) } };
}

export async function listVehicles({ db, req }) {
  const driver = await getDriverRecord(db, req.auth);
  const [rows] = await db.query(
    `SELECT id, vehicle_type, brand_model, plate_number, stnk_number, is_primary
       FROM vehicles WHERE driver_id = ? ORDER BY id`,
    [driver.id]
  );
  return {
    data: rows.map((row) => ({
      id: String(row.id),
      vehicleType: row.vehicle_type,
      brandModel: row.brand_model,
      plateNumber: row.plate_number,
      stnkNumber: row.stnk_number,
      isPrimary: Boolean(row.is_primary),
    })),
  };
}

export async function submitDocument({ db, req }) {
  const driver = await getDriverRecord(db, req.auth);
  if (!DOCUMENT_TYPES.includes(req.body.documentType)) {
    throw new AppError(422, 'DOCUMENT_TYPE_INVALID', 'Jenis dokumen tidak dikenal.');
  }
  const storageRef = `local_private/pending/${randomUUID()}`;
  await db.query(
    `INSERT INTO driver_documents (driver_id, document_type, status, storage_ref)
     VALUES (?, ?, 'PENDING', ?)
     ON DUPLICATE KEY UPDATE status = 'PENDING', storage_ref = VALUES(storage_ref), review_note = NULL`,
    [driver.id, req.body.documentType, storageRef]
  );
  return {
    status: 201,
    data: {
      driverId: String(driver.id),
      documentType: req.body.documentType,
      status: 'PENDING',
      storageRef,
    },
  };
}

export async function getVerification({ db, req }) {
  const driver = await getDriverRecord(db, req.auth);
  const [documents] = await db.query(
    `SELECT document_type, status, review_note FROM driver_documents WHERE driver_id = ? ORDER BY document_type`,
    [driver.id]
  );
  return {
    data: {
      driverId: String(driver.id),
      verificationStatus: driver.verification_status,
      documents: documents.map((doc) => ({
        documentType: doc.document_type,
        status: doc.status,
        reviewNote: doc.review_note,
      })),
    },
  };
}

export async function createSavedAddress({ db, req }) {
  const userId = await getUserId(db, req.auth);
  const [result] = await db.query(
    `INSERT INTO saved_addresses
      (user_id, label, address_line, latitude, longitude, is_favorite)
     VALUES (?, ?, ?, ?, ?, ?)`,
    [
      userId,
      req.body.label.trim(),
      req.body.addressLine.trim(),
      req.body.latitude ?? null,
      req.body.longitude ?? null,
      req.body.isFavorite === true ? 1 : 0,
    ]
  );
  return { status: 201, data: { addressId: String(result.insertId) } };
}

export async function listSavedAddresses({ db, req }) {
  const userId = await getUserId(db, req.auth);
  const [rows] = await db.query(
    `SELECT id, label, address_line, latitude, longitude, is_favorite
       FROM saved_addresses WHERE user_id = ? ORDER BY is_favorite DESC, id`,
    [userId]
  );
  return {
    data: rows.map((row) => ({
      id: String(row.id),
      label: row.label,
      addressLine: row.address_line,
      latitude: row.latitude,
      longitude: row.longitude,
      isFavorite: Boolean(row.is_favorite),
    })),
  };
}

export async function updateLocation({ db, req }) {
  const driver = await getDriverRecord(db, req.auth);
  await db.query(
    'INSERT INTO driver_locations (driver_id, latitude, longitude, recorded_at) VALUES (?, ?, ?, ?)',
    [driver.id, req.body.lat, req.body.lng, req.body.recordedAt]
  );
  return { data: { recorded: true, driverId: String(driver.id) } };
}

export async function getTracking({ db, req }) {
  const orderId = req.params.id ?? req.params.orderId;
  const [rows] = await db.query(
    `SELECT dl.latitude, dl.longitude, dl.recorded_at
       FROM driver_locations dl
       JOIN orders o ON o.driver_id = dl.driver_id
      WHERE o.id = ?
      ORDER BY dl.recorded_at DESC
      LIMIT 1`,
    [orderId]
  );
  const point = rows[0];
  return {
    data: point
      ? { latitude: point.latitude, longitude: point.longitude, recordedAt: point.recorded_at }
      : null,
    meta: { locationUnavailable: !point },
  };
}

export async function listNotifications({ db, req }) {
  const userId = await getUserId(db, req.auth);
  const { page = 1, limit = 20, isRead } = req.validated?.query ?? {};
  const clauses = ['user_id = ?'];
  const params = [userId];
  if (isRead !== undefined) {
    clauses.push(isRead === 'true' ? 'read_at IS NOT NULL' : 'read_at IS NULL');
  }
  const where = clauses.join(' AND ');
  const [[countRow], rows] = await Promise.all([
    db.query(`SELECT COUNT(*) AS total FROM notifications WHERE ${where}`, params),
    db.query(
      `SELECT id, type, title, body, payload, read_at, created_at
         FROM notifications WHERE ${where}
        ORDER BY created_at DESC LIMIT ? OFFSET ?`,
      [...params, limit, (page - 1) * limit]
    ),
  ]);
  return {
    data: rows.map((row) => ({
      id: String(row.id),
      type: row.type,
      title: row.title,
      body: row.body,
      payload: row.payload,
      isRead: Boolean(row.read_at),
      createdAt: row.created_at,
    })),
    meta: { page, limit, total: countRow.total },
  };
}

export async function markNotificationRead({ db, req }) {
  const userId = await getUserId(db, req.auth);
  const [result] = await db.query(
    'UPDATE notifications SET read_at = NOW(3) WHERE id = ? AND user_id = ? AND read_at IS NULL',
    [req.params.id, userId]
  );
  if (result.affectedRows === 0) {
    throw new AppError(404, 'NOTIFICATION_NOT_FOUND', 'Notifikasi tidak ditemukan.');
  }
  return { data: { id: String(req.params.id), isRead: true } };
}

export async function createSosEvent({ db, req }) {
  const userId = await getUserId(db, req.auth);
  const [result] = await db.query(
    `INSERT INTO sos_events (order_id, user_id, latitude, longitude, status)
     VALUES (?, ?, ?, ?, 'OPEN')`,
    [req.body.orderId ?? null, userId, req.body.latitude ?? null, req.body.longitude ?? null]
  );
  return {
    status: 201,
    data: {
      sosId: String(result.insertId),
      status: 'OPEN',
      recipientConfigured: false,
    },
    meta: { gateIds: ['TD-18', 'TD-22'], recipientPending: true },
  };
}

export async function sendOrderMessage({ db, req }) {
  const userId = await getUserId(db, req.auth);
  const [result] = await db.query(
    `INSERT INTO order_messages (order_id, sender_id, sender_role, body)
     VALUES (?, ?, ?, ?)`,
    [req.params.orderId, userId, req.auth.role, req.body.body.trim()]
  );
  return { status: 201, data: { messageId: String(result.insertId) } };
}

export async function listOrderMessages({ db, req }) {
  const [rows] = await db.query(
    `SELECT id, sender_role, body, created_at
       FROM order_messages WHERE order_id = ? ORDER BY created_at, id`,
    [req.params.orderId]
  );
  return {
    data: rows.map((row) => ({
      id: String(row.id),
      senderRole: row.sender_role,
      body: row.body,
      createdAt: row.created_at,
    })),
  };
}
