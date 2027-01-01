import { AppError } from '../middlewares/errorHandler.js';

const COMPLETED_STATUSES = new Set(['COMPLETED', 'DELIVERED']);
const RATING_WINDOW_MS = 24 * 60 * 60 * 1000;

async function getRatingContext(connection, orderId, auth, lock = false) {
  const [orders] = await connection.execute(
    `SELECT o.id, o.customer_id, o.driver_id, o.status, o.updated_at,
            d.user_id AS driver_user_id,
            COALESCE((
              SELECT MAX(h.created_at) FROM order_status_history h
               WHERE h.order_id = o.id AND h.to_status IN ('COMPLETED', 'DELIVERED')
            ), o.updated_at) AS completed_at
       FROM orders o
       LEFT JOIN drivers d ON d.id = o.driver_id
      WHERE o.id = $1
      ${lock ? 'FOR UPDATE OF o' : ''}`,
    [orderId],
  );
  const order = orders[0];
  if (!order) throw new AppError(404, 'ORDER_NOT_FOUND', 'Pesanan tidak ditemukan.');

  const [users] = await connection.execute(
    'SELECT id FROM users WHERE public_id = $1 LIMIT 1',
    [auth.userId],
  );
  if (!users[0]) throw new AppError(404, 'USER_NOT_FOUND', 'Akun pengguna tidak ditemukan.');
  const actorId = users[0].id;
  let ratedUserId;
  if (auth.role === 'customer' && String(order.customer_id) === String(actorId)) {
    ratedUserId = order.driver_user_id;
  } else if (auth.role === 'driver' && String(order.driver_user_id) === String(actorId)) {
    ratedUserId = order.customer_id;
  } else {
    throw new AppError(404, 'ORDER_NOT_FOUND', 'Pesanan tidak ditemukan.');
  }
  if (!ratedUserId) throw new AppError(409, 'ORDER_DRIVER_NOT_ASSIGNED', 'Pesanan belum memiliki Driver.');
  if (!COMPLETED_STATUSES.has(order.status)) {
    throw new AppError(409, 'ORDER_NOT_COMPLETED', 'Rating tersedia setelah pesanan selesai.');
  }

  return { order, actorId, ratedUserId };
}

function ratingWindow(completedAt) {
  const completedAtMs = new Date(completedAt).getTime();
  const editableUntil = new Date(completedAtMs + RATING_WINDOW_MS).toISOString();
  return { editableUntil, canEdit: Date.now() < completedAtMs + RATING_WINDOW_MS };
}

export async function getOrderRating({ db, req }) {
  const result = await db.withTransaction(async (connection) => {
    const { order, actorId } = await getRatingContext(connection, req.params.orderId, req.auth);
    const [ratings] = await connection.execute(
      `SELECT rating, created_at, updated_at FROM order_ratings
        WHERE order_id = $1 AND rater_user_id = $2 LIMIT 1`,
      [order.id, actorId],
    );
    const current = ratings[0] ?? null;
    return {
      orderId: String(order.id),
      rating: current ? Number(current.rating) : null,
      ratingRole: req.auth.role,
      createdAt: current?.created_at ?? null,
      updatedAt: current?.updated_at ?? null,
      ...ratingWindow(order.completed_at),
    };
  });
  return { data: result };
}

export async function submitOrderRating({ db, req }) {
  const result = await db.withTransaction(async (connection) => {
    const { order, actorId, ratedUserId } = await getRatingContext(
      connection,
      req.params.orderId,
      req.auth,
      true,
    );
    const window = ratingWindow(order.completed_at);
    if (!window.canEdit) {
      throw new AppError(409, 'RATING_WINDOW_CLOSED', 'Batas perubahan rating 24 jam telah berakhir.');
    }

    const [ratings] = await connection.execute(
      `INSERT INTO order_ratings (order_id, rater_user_id, rated_user_id, rating)
       VALUES ($1, $2, $3, $4)
       ON CONFLICT (order_id, rater_user_id) DO UPDATE
         SET rated_user_id = EXCLUDED.rated_user_id,
             rating = EXCLUDED.rating,
             updated_at = NOW()
       RETURNING rating, created_at, updated_at`,
      [order.id, actorId, ratedUserId, req.body.rating],
    );
    const current = ratings[0];
    return {
      orderId: String(order.id),
      rating: Number(current.rating),
      ratingRole: req.auth.role,
      createdAt: current.created_at,
      updatedAt: current.updated_at,
      ...window,
    };
  });
  return { data: result };
}
