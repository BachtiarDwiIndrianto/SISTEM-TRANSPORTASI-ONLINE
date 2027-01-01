import { createHash } from 'node:crypto';
import { DOCUMENT_TYPES } from '../config/constants.js';
import { getDriverRecord, getUserId } from './identity.js';
import { getRouteDistanceMeters } from './osrmRouteService.js';
import { encryptDeviceToken } from '../utils/deviceTokenCipher.js';
import { AppError } from '../middlewares/errorHandler.js';

const PUBLIC_USER_FIELDS =
  'id, public_id, name, phone, email, gender, role, account_status, phone_verified_at, email_verified_at, created_at';

export async function getCustomerProfile({ db, req }) {
  const [rows] = await db.query(
    `SELECT ${PUBLIC_USER_FIELDS} FROM users WHERE public_id = $1 LIMIT 1`,
    [req.auth.userId]
  );
  if (!rows[0]) throw new AppError(404, 'USER_NOT_FOUND', 'Profil pelanggan tidak ditemukan.');
  return { data: rows[0] };
}

export async function getCustomerWallet({ db, req }) {
  const userId = await getUserId(db, req.auth);
  const [[walletRows], [transactions]] = await Promise.all([
    db.query('SELECT id,balance,currency,updated_at FROM customer_wallets WHERE user_id=$1 LIMIT 1', [userId]),
    db.query(`SELECT t.reference,t.transaction_type,t.amount,t.balance_after,t.created_at,o.public_id
      FROM wallet_transactions t JOIN customer_wallets w ON w.id=t.wallet_id
      LEFT JOIN orders o ON o.id=t.order_id WHERE w.user_id=$1
      ORDER BY t.created_at DESC,t.id DESC LIMIT 20`, [userId]),
  ]);
  const wallet = walletRows[0];
  return { data: {
    balance: Number(wallet?.balance ?? 0),
    currency: wallet?.currency ?? 'IDR',
    updatedAt: wallet?.updated_at ?? null,
    transactions: transactions.map((row) => ({
      reference: row.reference,
      type: row.transaction_type,
      amount: Number(row.amount),
      balanceAfter: Number(row.balance_after),
      createdAt: row.created_at,
      orderId: row.public_id ?? null,
      isSimulated: String(row.reference).startsWith('coursework-fictitious-'),
    })),
    walletEnabledForCheckout: false,
  } };
}

export async function updateCustomerProfile({ db, req }) {
  const userId = await getUserId(db, req.auth);
  const fields = [];
  const values = [];
  if (req.body.name !== undefined) {
    fields.push(`name = $${fields.length + 1}`);
    values.push(req.body.name.trim());
  }
  if (req.body.gender !== undefined) {
    fields.push(`gender = $${fields.length + 1}`);
    values.push(req.body.gender);
  }
  if (fields.length === 0) {
    throw new AppError(422, 'NO_PROFILE_CHANGES', 'Tidak ada perubahan profil yang dikirim.');
  }
  await db.query(`UPDATE users SET ${fields.join(', ')} WHERE id = $${fields.length + 1}`, [...values, userId]);
  return getCustomerProfile({ db, req });
}

export async function getDriverProfile({ db, req }) {
  const userId = await getUserId(db, req.auth);
  const [[userRows], [driverRows]] = await Promise.all([
    db.query(`SELECT ${PUBLIC_USER_FIELDS} FROM users WHERE id = $1 LIMIT 1`, [userId]),
    db.query(
      `SELECT d.id, d.verification_status, d.availability_status,
              (SELECT COUNT(*) FROM vehicles v WHERE v.driver_id = d.id) AS vehicle_count
         FROM drivers d WHERE d.user_id = $1 LIMIT 1`,
      [userId]
    ),
  ]);
  if (!userRows[0] || !driverRows[0]) {
    throw new AppError(404, 'DRIVER_PROFILE_NOT_FOUND', 'Profil driver tidak ditemukan.');
  }
  return {
    data: {
      ...userRows[0],
      driver: {
        ...driverRows[0],
        id: String(driverRows[0].id),
        vehicle_count: Number(driverRows[0].vehicle_count ?? 0),
      },
    },
  };
}

export async function updateDriverProfile({ db, req }) {
  const userId = await getUserId(db, req.auth);
  await db.query('UPDATE users SET name = $1 WHERE id = $2', [req.body.name.trim(), userId]);
  return getDriverProfile({ db, req });
}

export async function updateDriverAvailability({ db, req }) {
  const driver = await getDriverRecord(db, req.auth);
  if (req.body.vehicleId) {
    const [vehicles] = await db.query(
      'SELECT id FROM vehicles WHERE id = $1 AND driver_id = $2 LIMIT 1',
      [req.body.vehicleId, driver.id]
    );
    if (!vehicles[0]) {
      throw new AppError(422, 'VEHICLE_NOT_OWNED', 'Kendaraan tidak terdaftar pada driver ini.');
    }
  }
  if (req.body.availabilityStatus === 'ONLINE') {
    const [vehicles] = await db.query(
      'SELECT COUNT(*) AS total FROM vehicles WHERE driver_id = $1',
      [driver.id]
    );
    if (Number(vehicles[0]?.total ?? 0) === 0) {
      throw new AppError(
        422,
        'VEHICLE_REQUIRED',
        'Driver harus memiliki kendaraan terdaftar sebelum berstatus ONLINE.'
      );
    }
  }
  await db.query(
    'UPDATE drivers SET availability_status = $1 WHERE id = $2',
    [req.body.availabilityStatus, driver.id]
  );
  return { data: { driverId: String(driver.id), availabilityStatus: req.body.availabilityStatus } };
}

export async function createVehicle({ db, req }) {
  const driver = await getDriverRecord(db, req.auth);
  const [countRows] = await db.query(
    'SELECT COUNT(*) AS total FROM vehicles WHERE driver_id = $1',
    [driver.id]
  );
  const isPrimary = Number(countRows[0]?.total ?? 0) === 0;
  const brandModel = req.body.brandModel.trim();
  const plateNumber = req.body.plateNumber.trim().toUpperCase();
  const stnkNumber = req.body.stnkNumber.trim().toUpperCase();
  const [result] = await db.query(
    `INSERT INTO vehicles (driver_id, vehicle_type, brand_model, plate_number, stnk_number, is_primary)
     VALUES ($1, $2, $3, $4, $5, $6)
     RETURNING id`,
    [
      driver.id,
      req.body.vehicleType,
      brandModel,
      plateNumber,
      stnkNumber,
      isPrimary,
    ]
  );
  const vehicleId = String(result[0].id);
  return {
    status: 201,
    data: {
      id: vehicleId,
      vehicleId,
      vehicleType: req.body.vehicleType,
      brandModel,
      plateNumber,
      stnkNumber,
      isPrimary,
    },
  };
}

export async function listVehicles({ db, req }) {
  const driver = await getDriverRecord(db, req.auth);
  const [rows] = await db.query(
    `SELECT id, vehicle_type, brand_model, plate_number, stnk_number, is_primary
       FROM vehicles WHERE driver_id = $1 ORDER BY id`,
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

export async function submitDocument({ db, req, storage }) {
  const driver = await getDriverRecord(db, req.auth);
  if (!DOCUMENT_TYPES.includes(req.body.documentType)) {
    throw new AppError(422, 'DOCUMENT_TYPE_INVALID', 'Jenis dokumen tidak dikenal.');
  }
  const encoded = req.body.fileBase64;
  if (typeof encoded !== 'string' || encoded.length > 7_000_000 || !/^[A-Za-z0-9+/]+={0,2}$/.test(encoded)) {
    throw new AppError(422, 'DOCUMENT_FILE_REQUIRED', 'Pilih berkas dokumen JPG, PNG, atau PDF terlebih dahulu.');
  }
  const bytes = Buffer.from(encoded, 'base64');
  if (bytes.toString('base64') !== encoded || bytes.length !== req.body.fileSizeBytes) {
    throw new AppError(422, 'DOCUMENT_FILE_INVALID', 'Format berkas dokumen tidak valid.');
  }
  const stored = await storage.savePrivateObject({ bytes, mimeType: req.body.mimeType });
  try {
    const [previousRows] = await db.query(
      'SELECT storage_ref FROM driver_documents WHERE driver_id = $1 AND document_type = $2 LIMIT 1',
      [driver.id, req.body.documentType]
    );
    await db.query(
      `INSERT INTO driver_documents (driver_id, document_type, status, storage_ref)
       VALUES ($1, $2, 'PENDING', $3)
       ON CONFLICT (driver_id, document_type)
       DO UPDATE SET status = 'PENDING', storage_ref = EXCLUDED.storage_ref, review_note = NULL`,
      [driver.id, req.body.documentType, stored.storageRef]
    );
    if (previousRows[0]?.storage_ref && previousRows[0].storage_ref !== stored.storageRef) {
      await storage.deletePrivateObject(previousRows[0].storage_ref).catch(() => {});
    }
  } catch (error) {
    await storage.deletePrivateObject(stored.storageRef).catch(() => {});
    throw error;
  }
  return {
    status: 201,
    data: {
      driverId: String(driver.id),
      documentType: req.body.documentType,
      status: 'PENDING',
      fileSize: stored.size,
    },
  };
}

export async function getVerification({ db, req }) {
  const driver = await getDriverRecord(db, req.auth);
  const [documents] = await db.query(
    `SELECT document_type, status, review_note, (storage_ref IS NOT NULL) AS has_private_file FROM driver_documents WHERE driver_id = $1 ORDER BY document_type`,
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
        hasPrivateFile: doc.has_private_file,
      })),
    },
  };
}

export async function createSavedAddress({ db, req }) {
  const userId = await getUserId(db, req.auth);
  const [result] = await db.query(
    `INSERT INTO saved_addresses
      (user_id, label, address_line, latitude, longitude, is_favorite)
     VALUES ($1, $2, $3, $4, $5, $6)
     RETURNING id`,
    [
      userId,
      req.body.label.trim(),
      req.body.addressLine.trim(),
      req.body.latitude ?? null,
      req.body.longitude ?? null,
      req.body.isFavorite === true,
    ]
  );
  return { status: 201, data: { addressId: String(result[0].id) } };
}

export async function listSavedAddresses({ db, req }) {
  const userId = await getUserId(db, req.auth);
  const [rows] = await db.query(
    `SELECT id, label, address_line, latitude, longitude, is_favorite
       FROM saved_addresses WHERE user_id = $1 ORDER BY is_favorite DESC, id`,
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
  if (req.body.orderId) {
    const [orders] = await db.query(
      `SELECT id FROM orders
        WHERE id = $1 AND driver_id = $2
          AND status IN ('ACCEPTED', 'DRIVER_EN_ROUTE', 'DRIVER_ARRIVED', 'IN_TRIP', 'PICKED_UP', 'IN_TRANSIT')
        LIMIT 1`,
      [req.body.orderId, driver.id]
    );
    if (!orders[0]) {
      throw new AppError(403, 'LOCATION_ORDER_FORBIDDEN', 'Lokasi hanya dapat dikirim untuk pesanan aktif milik Driver ini.');
    }
  } else if (driver.availability_status !== 'ONLINE') {
    throw new AppError(403, 'DRIVER_OFFLINE', 'Driver harus Online untuk mengirim lokasi.');
  }
  await db.query(
    'INSERT INTO driver_locations (driver_id, order_id, latitude, longitude, accuracy, heading, recorded_at) VALUES ($1, $2, $3, $4, $5, $6, $7)',
    [driver.id, req.body.orderId ?? null, req.body.lat, req.body.lng, req.body.accuracy ?? null, req.body.heading ?? null, req.body.recordedAt]
  );
  return { data: { recorded: true, driverId: String(driver.id) } };
}

export async function getTracking({ db, req }) {
  const orderId = req.params.id ?? req.params.orderId;
  const [orders] = await db.query(
    'SELECT id, customer_id, driver_id, pickup_lat, pickup_lng, dropoff_lat, dropoff_lng, status FROM orders WHERE id = $1 LIMIT 1',
    [orderId]
  );
  const order = orders[0];
  if (!order) throw new AppError(404, 'ORDER_NOT_FOUND', 'Pesanan tidak ditemukan.');
  if (req.auth.role === 'customer') {
    const userId = await getUserId(db, req.auth);
    if (String(order.customer_id) !== String(userId)) {
      throw new AppError(403, 'FORBIDDEN', 'Pesanan ini bukan milik Anda.');
    }
  }
  if (req.auth.role === 'driver') {
    const driver = await getDriverRecord(db, req.auth);
    if (String(order.driver_id) !== String(driver.id)) {
      throw new AppError(403, 'FORBIDDEN', 'Pesanan ini tidak ditugaskan kepada Anda.');
    }
  }
  const [rows] = await db.query(
    `SELECT dl.latitude, dl.longitude, dl.accuracy, dl.heading, dl.recorded_at
       FROM driver_locations dl
      WHERE dl.driver_id = $1 AND dl.order_id = $2 AND dl.recorded_at >= NOW() - INTERVAL '90 seconds'
      ORDER BY dl.recorded_at DESC
      LIMIT 1`,
    [order.driver_id, order.id]
  );
  const point = rows[0];
  let route = null;
  let routeUnavailable = false;
  if (point) {
    const target = ['IN_TRIP', 'PICKED_UP', 'IN_TRANSIT'].includes(order.status)
      ? { lat: order.dropoff_lat, lng: order.dropoff_lng }
      : { lat: order.pickup_lat, lng: order.pickup_lng };
    if (target.lat != null && target.lng != null) {
      try {
        route = await getRouteDistanceMeters({
          config: req.app?.locals?.config,
          pickup: { lat: Number(point.latitude), lng: Number(point.longitude) },
          dropoff: { lat: Number(target.lat), lng: Number(target.lng) },
        });
      } catch {
        routeUnavailable = true;
      }
    }
  }
  return {
    data: point
      ? { latitude: point.latitude, longitude: point.longitude, accuracy: point.accuracy, heading: point.heading, recordedAt: point.recorded_at, route }
      : null,
    meta: { locationUnavailable: !point, routeUnavailable },
  };
}

export async function listNotifications({ db, req }) {
  const userId = await getUserId(db, req.auth);
  const { page = 1, limit = 20, isRead } = req.validated?.query ?? {};
  const clauses = ['user_id = $1'];
  const params = [userId];
  if (isRead !== undefined) {
    clauses.push(isRead === 'true' ? 'read_at IS NOT NULL' : 'read_at IS NULL');
  }
  const where = clauses.join(' AND ');
  const [[countRows], [rows]] = await Promise.all([
    db.query(`SELECT COUNT(*) AS total FROM notifications WHERE ${where}`, params),
    db.query(
      `SELECT id, type, title, body, payload, read_at, created_at
         FROM notifications WHERE ${where}
        ORDER BY created_at DESC LIMIT $${params.length + 1} OFFSET $${params.length + 2}`,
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
    meta: { page, limit, total: Number(countRows[0]?.total ?? 0) },
  };
}

export async function registerDriverPushToken({ db, req }) {
  const encryptionKey = req.app?.locals?.config?.integrations?.pushTokenEncryptionKey;
  if (!encryptionKey) throw new AppError(503, 'PUSH_TOKEN_STORAGE_NOT_CONFIGURED', 'Penyimpanan token push terenkripsi belum dikonfigurasi.');
  const encrypted = encryptDeviceToken(req.body.token, encryptionKey);
  const tokenHash = createHash('sha256').update(req.body.token).digest('hex');
  await db.query(
    `INSERT INTO push_device_tokens (user_id, device_id, token_hash, platform, token_ciphertext, token_iv, token_tag)
     VALUES ($1, $2, $3, $4, $5, $6, $7)
     ON CONFLICT (user_id, device_id) DO UPDATE
       SET token_hash = EXCLUDED.token_hash, platform = EXCLUDED.platform,
           token_ciphertext = EXCLUDED.token_ciphertext, token_iv = EXCLUDED.token_iv,
           token_tag = EXCLUDED.token_tag, updated_at = NOW()`,
    [await getUserId(db, req.auth), req.body.deviceId, tokenHash, req.body.platform, encrypted.ciphertext, encrypted.iv, encrypted.tag]
  );
  return { data: { registered: true } };
}

export async function unregisterDriverPushToken({ db, req }) {
  await db.query(
    'DELETE FROM push_device_tokens WHERE user_id = $1 AND device_id = $2',
    [await getUserId(db, req.auth), req.body.deviceId]
  );
  return { data: { registered: false } };
}

export async function markNotificationRead({ db, req }) {
  const userId = await getUserId(db, req.auth);
  const [rows] = await db.query(
    'UPDATE notifications SET read_at = NOW() WHERE id = $1 AND user_id = $2 RETURNING id',
    [req.params.id, userId]
  );
  if (!rows[0]) {
    throw new AppError(404, 'NOTIFICATION_NOT_FOUND', 'Notifikasi tidak ditemukan.');
  }
  return { data: { id: String(req.params.id), isRead: true } };
}

export async function createSosEvent({ db, req }) {
  const userId = await getUserId(db, req.auth);
  const driver = req.auth.role === 'driver' ? await getDriverRecord(db, req.auth) : null;
  const created = await db.withTransaction(async (connection) => {
  if (req.body.orderId) {
    const [orders] = await connection.execute(
      `SELECT id FROM orders
        WHERE id = $1 AND (customer_id = $2 OR ($3::bigint IS NOT NULL AND driver_id = $3))
        LIMIT 1`,
      [req.body.orderId, userId, driver?.id ?? null]
    );
    if (!orders[0]) throw new AppError(404, 'ORDER_NOT_FOUND', 'Pesanan tidak ditemukan.');
  }
  const [result] = await connection.execute(
    `INSERT INTO sos_events (order_id, user_id, latitude, longitude, status)
     VALUES ($1, $2, $3, $4, 'OPEN')
     RETURNING id`,
    [req.body.orderId ?? null, userId, req.body.latitude ?? null, req.body.longitude ?? null]
  );
  await connection.execute(
    `INSERT INTO audit_logs (actor_id, actor_role, action, target_type, target_id, metadata)
     VALUES ($1, $2, 'SOS_CREATED', 'sos_event', $3, $4::jsonb)`,
    [userId, req.auth.role, String(result[0].id), JSON.stringify({ orderId: req.body.orderId ?? null, locationShared: req.body.latitude != null && req.body.longitude != null })]
  );
  const [adminNotifications] = await connection.execute(
    `INSERT INTO notifications (user_id, type, title, body, payload)
     SELECT id, 'SOS_ALERT', 'Peringatan keselamatan baru',
            'SOS tercatat dan menunggu tindak lanjut operasional.', $1::jsonb
       FROM users WHERE role = 'admin' AND account_status = 'ACTIVE'
     RETURNING id`,
    [JSON.stringify({ sosId: String(result[0].id), orderId: req.body.orderId ?? null })]
  );
  const [managerNotifications] = await connection.execute(
    `INSERT INTO notifications (user_id, type, title, body, payload)
     SELECT id, 'SOS_ALERT', 'Peringatan keselamatan baru',
            'SOS tercatat dan menunggu tindak lanjut operasional.', $1::jsonb
       FROM users WHERE role = 'manager' AND account_status = 'ACTIVE'
     RETURNING id`,
    [JSON.stringify({ sosId: String(result[0].id), orderId: req.body.orderId ?? null })]
  );
    return {
      sosId: result[0].id,
      adminNotificationsCreated: adminNotifications.length,
      managerNotificationsCreated: managerNotifications.length,
    };
  });
  return {
    status: 201,
    data: {
      sosId: String(created.sosId),
      status: 'OPEN',
      adminNotificationsCreated: created.adminNotificationsCreated,
      managerNotificationsCreated: created.managerNotificationsCreated,
      emergencyChannelConfigured: false,
    },
    meta: { gateIds: ['TD-18', 'TD-22'], externalEmergencyChannelConfigured: false },
  };
}

export async function sendOrderMessage({ db, req }) {
  const userId = await getUserId(db, req.auth);
  const [result] = await db.query(
    `INSERT INTO order_messages (order_id, sender_id, sender_role, body)
     VALUES ($1, $2, $3, $4)
     RETURNING id`,
    [req.params.orderId, userId, req.auth.role, req.body.body.trim()]
  );
  return { status: 201, data: { messageId: String(result[0].id) } };
}

export async function listOrderMessages({ db, req }) {
  const [rows] = await db.query(
    `SELECT id, sender_role, body, created_at
       FROM order_messages WHERE order_id = $1 ORDER BY created_at, id`,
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
