import { AppError } from '../middlewares/errorHandler.js';
import { getDriverRecord, getUserId } from './identity.js';

async function assertOrderParticipant(db, orderId, userId, role) {
  const participantId = role === 'driver'
    ? (await getDriverRecord(db, { userId })).id
    : null;
  const [rows] = await db.query(
    `SELECT id FROM orders
      WHERE id = $1 AND (customer_id = $2 OR ($3::bigint IS NOT NULL AND driver_id = $3))
      LIMIT 1`,
    [orderId, userId, participantId ?? null]
  );
  if (!rows[0]) throw new AppError(404, 'ORDER_NOT_FOUND', 'Pesanan tidak ditemukan.');
}

export async function createSupportComplaint({ db, req }) {
  const userId = await getUserId(db, req.auth);
  const { category, description, orderId } = req.body;
  if (orderId) await assertOrderParticipant(db, orderId, userId, req.auth.role);
  const subject = category.trim().slice(0, 160);
  const created = await db.withTransaction(async (connection) => {
    const [rows] = await connection.execute(
      `INSERT INTO complaints (order_id, complainant_id, subject, body, status)
       VALUES ($1, $2, $3, $4, 'OPEN')
       RETURNING id, status, created_at`,
      [orderId ?? null, userId, subject, description.trim()]
    );
    const complaint = rows[0];
    await connection.execute(
      `INSERT INTO audit_logs (actor_id, actor_role, action, target_type, target_id, metadata)
       VALUES ($1, $2, 'COMPLAINT_CREATED', 'complaint', $3, $4::jsonb)`,
      [userId, req.auth.role, String(complaint.id), JSON.stringify({ subject })]
    );
    const payload = JSON.stringify({ complaintId: String(complaint.id), orderId: orderId ?? null });
    const [adminNotifications] = await connection.execute(
      `INSERT INTO notifications (user_id, type, title, body, payload)
       SELECT id, 'COMPLAINT_NEW', 'Keluhan baru masuk', $1, $2::jsonb
         FROM users WHERE role = 'admin' AND account_status = 'ACTIVE'
       RETURNING id`,
      [`Tiket #${complaint.id} · ${subject}`, payload]
    );
    const [managerNotifications] = await connection.execute(
      `INSERT INTO notifications (user_id, type, title, body, payload)
       SELECT id, 'COMPLAINT_NEW', 'Keluhan baru masuk', $1, $2::jsonb
         FROM users WHERE role = 'manager' AND account_status = 'ACTIVE'
       RETURNING id`,
      [`Tiket #${complaint.id} · ${subject}`, payload]
    );
    return {
      ...complaint,
      adminNotificationsCreated: adminNotifications.length,
      managerNotificationsCreated: managerNotifications.length,
    };
  });
  return {
    status: 201,
    data: {
      id: String(created.id),
      category: subject,
      description: description.trim(),
      status: created.status,
      createdAt: created.created_at,
      adminNotificationsCreated: created.adminNotificationsCreated,
    },
  };
}

export async function listSupportComplaints({ db, req }) {
  const userId = await getUserId(db, req.auth);
  const { page = 1, limit = 20 } = req.validated.query;
  const params = [userId];
  const orderFilter = req.validated.query.orderId ? 'AND order_id = $2' : '';
  if (req.validated.query.orderId) params.push(req.validated.query.orderId);
  const limitParam = params.length + 1;
  const offsetParam = params.length + 2;
  params.push(limit, (page - 1) * limit);
  const [[countRows], [rows]] = await Promise.all([
    db.query(`SELECT COUNT(*) AS total FROM complaints WHERE complainant_id = $1 ${orderFilter}`, params.slice(0, orderFilter ? 2 : 1)),
    db.query(
      `SELECT id, order_id, subject, body, status, resolution_note, created_at, updated_at
         FROM complaints WHERE complainant_id = $1 ${orderFilter}
        ORDER BY created_at DESC, id DESC LIMIT $${limitParam} OFFSET $${offsetParam}`,
      params
    ),
  ]);
  return {
    data: rows.map((row) => ({
      id: String(row.id),
      orderId: row.order_id == null ? null : String(row.order_id),
      category: row.subject,
      description: row.body,
      status: row.status,
      resolutionNote: row.resolution_note,
      createdAt: row.created_at,
      updatedAt: row.updated_at,
    })),
    meta: { page, limit, total: Number(countRows[0]?.total ?? 0) },
  };
}

export async function listAdminSosEvents({ db, req }) {
  const { page = 1, limit = 20, status } = req.validated?.query ?? {};
  const params = [];
  const where = status ? (params.push(status), 'WHERE s.status = $1') : '';
  const [[countRows], [rows]] = await Promise.all([
    db.query(`SELECT COUNT(*) AS total FROM sos_events s ${where}`, params),
    db.query(
      `SELECT s.id, s.order_id, o.public_id, s.user_id, u.name AS reporter_name,
              u.role AS reporter_role, s.latitude, s.longitude, s.status,
              s.resolution_note, s.assigned_admin_id, owner.name AS assigned_admin_name,
              owner.public_id AS assigned_admin_public_id, s.created_at, s.updated_at
         FROM sos_events s
         JOIN users u ON u.id = s.user_id
         LEFT JOIN users owner ON owner.id = s.assigned_admin_id
         LEFT JOIN orders o ON o.id = s.order_id
         ${where}
        ORDER BY s.created_at DESC, s.id DESC
        LIMIT $${params.length + 1} OFFSET $${params.length + 2}`,
      [...params, limit, (page - 1) * limit]
    ),
  ]);
  return {
    data: rows.map((row) => ({
      id: String(row.id),
      orderId: row.order_id == null ? null : String(row.order_id),
      publicId: row.public_id,
      reporterName: row.reporter_name,
      reporterRole: row.reporter_role,
      latitude: row.latitude == null ? null : Number(row.latitude),
      longitude: row.longitude == null ? null : Number(row.longitude),
      status: row.status,
      resolutionNote: row.resolution_note,
      assignedAdmin: row.assigned_admin_id == null ? null : { id: String(row.assigned_admin_public_id), name: row.assigned_admin_name },
      createdAt: row.created_at,
      updatedAt: row.updated_at,
    })),
    meta: { page, limit, total: Number(countRows[0]?.total ?? 0) },
  };
}

export async function listAdminSupportAudit({ db, req }) {
  const targetType = req.params.kind === 'complaints' ? 'complaint' : 'sos_event';
  const [rows] = await db.query(
    `SELECT a.action, a.actor_role, u.name AS actor_name, a.metadata, a.created_at
       FROM audit_logs a LEFT JOIN users u ON u.id = a.actor_id
      WHERE a.target_type = $1 AND a.target_id = $2
      ORDER BY a.created_at DESC, a.id DESC LIMIT 50`,
    [targetType, req.params.id]
  );
  return { data: rows.map((row) => ({ action: row.action, actorRole: row.actor_role, actorName: row.actor_name, metadata: row.metadata ?? {}, createdAt: row.created_at })) };
}

export async function updateAdminSosEvent({ db, req }) {
  const { status, resolutionNote, assignedToMe } = req.body;
  return db.withTransaction(async (connection) => {
    const [[event]] = await connection.execute(
      `SELECT id, user_id, status, resolution_note, assigned_admin_id FROM sos_events WHERE id = $1 FOR UPDATE`,
      [req.params.id]
    );
    if (!event) throw new AppError(404, 'SOS_EVENT_NOT_FOUND', 'Laporan SOS tidak ditemukan.');
    const [[actor]] = await connection.execute(`SELECT id FROM users WHERE public_id = $1 AND role = 'admin'`, [req.auth.userId]);
    if (!actor) throw new AppError(403, 'ADMIN_ACCOUNT_NOT_FOUND', 'Akun Admin tidak ditemukan.');
    const nextStatus = status ?? event.status;
    const note = resolutionNote === undefined ? event.resolution_note : resolutionNote?.trim() || null;
    const ownerId = assignedToMe === true ? actor.id : assignedToMe === false ? null : event.assigned_admin_id;
    const [updatedRows] = await connection.execute(
      `UPDATE sos_events
          SET status = $1, resolution_note = $2, assigned_admin_id = $3, updated_at = NOW()
        WHERE id = $4
        RETURNING id, status, resolution_note, assigned_admin_id, updated_at`,
      [nextStatus, note, ownerId, event.id]
    );
    const changed = event.status !== nextStatus || event.resolution_note !== note || String(event.assigned_admin_id ?? '') !== String(ownerId ?? '');
    if (!changed) return { data: { id: String(event.id), status: nextStatus, resolutionNote: note, updatedAt: event.updated_at } };
    await connection.execute(
      `INSERT INTO audit_logs (actor_id, actor_role, action, target_type, target_id, metadata)
       VALUES ($1, 'admin', 'SOS_CASE_UPDATED', 'sos_event', $2, $3)`,
      [actor.id, String(event.id), JSON.stringify({ previousStatus: event.status, status: nextStatus, assignedAdminId: ownerId, resolutionNote: note })]
    );
    if (event.status !== nextStatus || event.resolution_note !== note) {
      await connection.execute(
        `INSERT INTO notifications (user_id, type, title, body, payload)
         VALUES ($1, 'SOS_STATUS_UPDATED', 'Pembaruan laporan SOS', $2, $3::jsonb)`,
        [event.user_id, `Status laporan SOS #${event.id}: ${nextStatus}.`, JSON.stringify({ sosId: String(event.id), status: nextStatus, resolutionNote: note })]
      );
    }
    return {
      data: {
        id: String(updatedRows[0].id),
        status: updatedRows[0].status,
        resolutionNote: updatedRows[0].resolution_note,
        assignedAdminId: updatedRows[0].assigned_admin_id == null ? null : String(updatedRows[0].assigned_admin_id),
        updatedAt: updatedRows[0].updated_at,
      },
    };
  });
}

export async function listManagerSupportEvents({ db, req }) {
  const { page = 1, limit = 20 } = req.validated?.query ?? {};
  const offset = (page - 1) * limit;
  const [[sosCount], [sosRows], [complaintCount], [complaintRows]] = await Promise.all([
    db.query(`SELECT COUNT(*) AS total,
                     COUNT(*) FILTER (WHERE status = 'OPEN') AS open
                FROM sos_events`),
    db.query(
      `SELECT s.id, o.public_id, u.role AS reporter_role, s.status, s.created_at
         FROM sos_events s
         JOIN users u ON u.id = s.user_id
         LEFT JOIN orders o ON o.id = s.order_id
        ORDER BY s.created_at DESC, s.id DESC LIMIT $1 OFFSET $2`,
      [limit, offset]
    ),
    db.query(`SELECT COUNT(*) AS total,
                     COUNT(*) FILTER (WHERE status IN ('OPEN', 'IN_PROGRESS')) AS open
                FROM complaints`),
    db.query(
      `SELECT c.id, o.public_id, u.role AS reporter_role, c.subject, c.status, c.created_at
         FROM complaints c
         JOIN users u ON u.id = c.complainant_id
         LEFT JOIN orders o ON o.id = c.order_id
        ORDER BY c.created_at DESC, c.id DESC LIMIT $1 OFFSET $2`,
      [limit, offset]
    ),
  ]);
  return {
    data: {
      sosEvents: sosRows.map((row) => ({
        id: String(row.id),
        publicId: row.public_id,
        reporterRole: row.reporter_role,
        status: row.status,
        createdAt: row.created_at,
      })),
      complaints: complaintRows.map((row) => ({
        id: String(row.id),
        publicId: row.public_id,
        reporterRole: row.reporter_role,
        subject: row.subject,
        status: row.status,
        createdAt: row.created_at,
      })),
    },
    meta: {
      page,
      limit,
      totals: {
        sosEvents: Number(sosCount[0]?.total ?? 0),
        openSosEvents: Number(sosCount[0]?.open ?? 0),
        complaints: Number(complaintCount[0]?.total ?? 0),
        openComplaints: Number(complaintCount[0]?.open ?? 0),
      },
    },
  };
}
