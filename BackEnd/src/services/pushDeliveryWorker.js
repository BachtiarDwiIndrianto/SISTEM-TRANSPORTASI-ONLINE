import { decryptDeviceToken } from '../utils/deviceTokenCipher.js';

const BATCH_SIZE = 25;
const MAX_ATTEMPTS = 8;

export function createPushDeliveryWorker({ db, provider, encryptionKey, logger = console }) {
  let running = false;
  async function runOnce() {
    if (running || !provider?.getDescriptor?.().active || !db?.isEnabled?.()) return 0;
    running = true;
    let delivered = 0;
    try {
      const [jobs] = await db.query(
        `SELECT q.id, q.attempts, n.title, n.body, n.payload,
                t.id AS device_token_id, t.token_ciphertext, t.token_iv, t.token_tag
           FROM push_delivery_queue q
           JOIN notifications n ON n.id = q.notification_id
           JOIN push_device_tokens t ON t.id = q.device_token_id
          WHERE q.status IN ('PENDING', 'RETRY') AND q.next_attempt_at <= NOW()
          ORDER BY q.created_at ASC LIMIT $1`, [BATCH_SIZE]
      );
      for (const job of jobs) {
        try {
          const token = decryptDeviceToken({ ciphertext: job.token_ciphertext, iv: job.token_iv, tag: job.token_tag }, encryptionKey);
          const result = await provider.sendPush({ token, title: job.title, body: job.body, data: job.payload ?? {} });
          if (result.sent) {
            await db.query(`UPDATE push_delivery_queue SET status = 'SENT', sent_at = NOW(), last_error = NULL WHERE id = $1`, [job.id]);
            delivered += 1;
          } else if (result.invalidToken) {
            await db.withTransaction(async (connection) => {
              await connection.execute('DELETE FROM push_device_tokens WHERE id = $1', [job.device_token_id]);
              await connection.execute(`UPDATE push_delivery_queue SET status = 'INVALID_TOKEN', attempts = attempts + 1, last_error = $2 WHERE id = $1`, [job.id, result.providerCode]);
            });
          } else {
            const attempts = Number(job.attempts) + 1;
            await db.query(
              `UPDATE push_delivery_queue SET attempts = $2,
                 status = CASE WHEN $2 >= $3 THEN 'FAILED' ELSE 'RETRY' END,
                 next_attempt_at = NOW() + LEAST(3600, (30 * power(2, LEAST($2, 7)))::int) * INTERVAL '1 second',
                 last_error = $4 WHERE id = $1`,
              [job.id, attempts, MAX_ATTEMPTS, result.providerCode]
            );
          }
        } catch (error) {
          logger.error?.(JSON.stringify({ event: 'push_delivery_failed', queueId: String(job.id), errorName: error?.name ?? 'Error' }));
          await db.query(
            `UPDATE push_delivery_queue SET attempts = attempts + 1,
               status = CASE WHEN attempts + 1 >= $2 THEN 'FAILED' ELSE 'RETRY' END,
               next_attempt_at = NOW() + 60 * INTERVAL '1 second', last_error = 'DELIVERY_ERROR'
             WHERE id = $1`, [job.id, MAX_ATTEMPTS]
          ).catch(() => {});
        }
      }
    } finally { running = false; }
    return delivered;
  }
  return Object.freeze({ runOnce });
}
