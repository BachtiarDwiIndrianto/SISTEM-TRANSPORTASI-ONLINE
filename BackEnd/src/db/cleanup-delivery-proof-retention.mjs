import { loadEnv } from '../config/env.js';
import { createDatabaseClient } from './databaseClient.js';
import { createPrivateDocumentStorage } from '../integrations/storage/privateDocumentStorage.js';

const apply = process.argv.includes('--apply');
const config = loadEnv();
if (!config.db.enabled || config.isProduction) {
  throw new Error('Delivery proof retention requires an enabled non-production database.');
}
const db = createDatabaseClient(config);
const storage = createPrivateDocumentStorage({ localStorageDir: config.integrations.localStorageDir });
try {
  const [rows] = await db.query(
    `SELECT s.order_id, s.photo_ref, s.handover_at
       FROM shipment_details s
       JOIN orders o ON o.id = s.order_id
      WHERE s.photo_ref LIKE 'delivery-handover/%'
        AND s.handover_at < NOW() - INTERVAL '90 days'
        AND NOT EXISTS (SELECT 1 FROM complaints c WHERE c.order_id = o.id)
      ORDER BY s.handover_at ASC`
  );
  console.info(JSON.stringify({ mode: apply ? 'apply' : 'dry-run', eligibleCount: rows.length, retainedDays: 90, excludedForComplaint: true }));
  if (!apply) process.exitCode = rows.length ? 2 : 0;
  if (apply) {
    let deleted = 0;
    for (const row of rows) {
      await db.withTransaction(async (connection) => {
        const [updated] = await connection.execute(
          `UPDATE shipment_details SET photo_ref = NULL
            WHERE order_id = $1 AND photo_ref = $2
              AND handover_at < NOW() - INTERVAL '90 days'
              AND NOT EXISTS (SELECT 1 FROM complaints c WHERE c.order_id = shipment_details.order_id)
          RETURNING order_id`, [row.order_id, row.photo_ref]
        );
        if (!updated.length) return;
        await connection.execute(
          `INSERT INTO audit_logs (actor_role, action, target_type, target_id, metadata)
           VALUES ('system', 'DELIVERY_PROOF_RETENTION_DELETE', 'order', $1, $2::jsonb)`,
          [String(row.order_id), JSON.stringify({ retainedDays: 90, deletedAt: new Date().toISOString() })]
        );
      });
      if (await storage.hasPrivateObject(row.photo_ref)) {
        await storage.deletePrivateObject(row.photo_ref);
      }
      deleted += 1;
    }
    console.info(JSON.stringify({ deletedCount: deleted }));
  }
} catch {
  console.error('Delivery proof retention check failed; database details suppressed.');
  process.exitCode = 1;
} finally {
  await db.close();
}
