import { updatePromoRedemption } from './promoService.js';

const SEARCH_LIMIT_MINUTES = 10;
const SEARCH_EXPIRY_INTERVAL_MS = 15_000;

export async function markOrderNoDriver(connection, order) {
  const [updated] = await connection.execute(
    `UPDATE orders SET status = 'NO_DRIVER', version = version + 1
      WHERE id = $1 AND driver_id IS NULL AND status = $2
      RETURNING id, customer_id, version`,
    [order.id, order.status]
  );
  if (!updated[0]) return false;
  await connection.execute(
    `UPDATE order_offers SET status = 'EXPIRED', responded_at = NOW()
      WHERE order_id = $1 AND status = 'OFFERED'`, [order.id]
  );
  await connection.execute(
    `UPDATE payments SET status = 'CANCELLED'
      WHERE order_id = $1 AND status IN ('PENDING', 'UNPAID')`, [order.id]
  );
  await connection.execute(
    `INSERT INTO order_status_history (order_id, from_status, to_status, actor_role, note)
     VALUES ($1, $2, 'NO_DRIVER', 'system', 'Pencarian Driver berakhir setelah 10 menit')`,
    [order.id, order.status]
  );
  await updatePromoRedemption(connection, order.id, 'RELEASED', { reason: 'NO_DRIVER' });
  await connection.execute(
    `INSERT INTO notifications (user_id, type, title, body, payload)
     VALUES ($1, 'ORDER_NO_DRIVER', 'Driver belum tersedia',
             'Pencarian Driver berakhir. Kuota Promo telah dilepaskan; Anda dapat memesan kembali.', $2::jsonb)`,
    [updated[0].customer_id, JSON.stringify({ orderId: String(order.id), status: 'NO_DRIVER' })]
  );
  return true;
}

export async function expireUnassignedOrderSearches({ db }) {
  if (!db?.isEnabled?.()) return 0;
  return db.withTransaction(async (connection) => {
    await connection.execute(
      `UPDATE order_offers SET status = 'EXPIRED', responded_at = NOW()
        WHERE status = 'OFFERED' AND offered_at <= NOW() - INTERVAL '30 seconds'`
    );
    const [orders] = await connection.execute(
      `SELECT id, customer_id, service_code, status, updated_at
         FROM orders
        WHERE driver_id IS NULL AND updated_at <= NOW() - ($1 * INTERVAL '1 minute')
          AND ((service_code = 'FOOD' AND status = 'READY_FOR_PICKUP')
            OR (service_code <> 'FOOD' AND status = 'CREATED'))
        ORDER BY updated_at, id
        LIMIT 100 FOR UPDATE SKIP LOCKED`,
      [SEARCH_LIMIT_MINUTES]
    );
    let expired = 0;
    for (const order of orders) {
      if (await markOrderNoDriver(connection, order)) expired += 1;
    }
    return expired;
  });
}

export function startOrderLifecycleScheduler({ db, intervalMs = SEARCH_EXPIRY_INTERVAL_MS } = {}) {
  if (!db?.isEnabled?.()) return Object.freeze({ stop() {}, expireNow: async () => 0 });
  let stopped = false;
  let running = false;
  async function expireNow() {
    if (stopped || running) return 0;
    running = true;
    try {
      const expired = await expireUnassignedOrderSearches({ db });
      if (expired > 0) console.info(JSON.stringify({ event: 'order_searches_expired', count: expired }));
      return expired;
    } catch (error) {
      console.error(JSON.stringify({ event: 'order_search_expiry_failed', message: error?.message ?? 'unknown error' }));
      return 0;
    } finally {
      running = false;
    }
  }
  void expireNow();
  const timer = setInterval(() => void expireNow(), intervalMs);
  timer.unref?.();
  return Object.freeze({
    expireNow,
    stop() { stopped = true; clearInterval(timer); },
  });
}
