import { readFile } from 'node:fs/promises';
import { loadEnv } from '../config/env.js';
import { createDatabaseClient } from './databaseClient.js';

const config = loadEnv();
if (!config.db.enabled || config.isProduction) {
  throw new Error('Payment event migration requires an enabled non-production database.');
}
const db = createDatabaseClient(config);
try {
  const sql = await readFile(new URL('./payment-provider-events-migration.sql', import.meta.url), 'utf8');
  await db.query(sql);
  const [rows] = await db.query("SELECT to_regclass('public.payment_provider_events') IS NOT NULL AS table_exists");
  if (rows[0]?.table_exists !== true) throw new Error('Payment event ledger table was not found after migration.');
  console.info('Payment provider event migration applied and verified.');
} catch {
  console.error('Payment provider event migration failed; connection details suppressed.');
  process.exitCode = 1;
} finally {
  await db.close();
}
