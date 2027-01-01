import { readFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import pg from 'pg';
import { AppError } from '../middlewares/errorHandler.js';
import { PHASE0_GATES } from '../config/constants.js';

const { Pool } = pg;
const SCHEMA_PATH = fileURLToPath(new URL('./schema.sql', import.meta.url));

export function createDatabaseClient(config) {
  const dbConfig = config?.db ?? { enabled: false };
  let pool = null;

  function assertDatabaseReady() {
    if (!dbConfig.enabled) {
      throw new AppError(
        501,
        'DATABASE_NOT_ACTIVE',
        'Koneksi database belum diaktifkan pada runtime ini.',
        [{ gates: PHASE0_GATES.DATABASE_DDL, active: false }]
      );
    }
  }

  function getPool() {
    assertDatabaseReady();
    if (!pool) {
      // Supabase (dan PostgreSQL umumnya) mendukung DATABASE_URL sebagai connection string lengkap.
      // Jika DATABASE_URL tersedia, gunakan langsung; jika tidak, bangun dari komponen individual.
      const connectionConfig = process.env.DATABASE_URL
        ? {
            connectionString: process.env.DATABASE_URL,
            ssl: dbConfig.ssl ? { rejectUnauthorized: false } : false,
          }
        : {
            host: dbConfig.host ?? '127.0.0.1',
            port: dbConfig.port ?? 5432,
            user: process.env.DB_USER || 'postgres',
            password: process.env.DB_PASSWORD || '',
            database: dbConfig.name ?? 'postgres',
            ssl: dbConfig.ssl ? { rejectUnauthorized: false } : false,
          };

      pool = new Pool({
        ...connectionConfig,
        max: 10,
        idleTimeoutMillis: 30_000,
        connectionTimeoutMillis: 5_000,
      });

      pool.on('error', (err) => {
        console.error('[db] Unexpected pool error:', err.message);
      });
    }
    return pool;
  }

  return Object.freeze({
    isEnabled: () => Boolean(dbConfig.enabled),

    getStatus: () => ({
      active: Boolean(dbConfig.enabled),
      enabledInEnv: Boolean(dbConfig.enabled),
      host: dbConfig.host ?? '127.0.0.1',
      port: dbConfig.port ?? 5432,
      database: dbConfig.name ?? 'postgres',
      gates: PHASE0_GATES.DATABASE_DDL,
      statusLabel: dbConfig.enabled
        ? '[AKTIF - RUNTIME LOKAL]'
        : '[BELUM AKTIF - MENUNGGU TD-16 & TD-17]',
    }),

    // query(sql, params) — params pakai $1, $2, ... (gaya PostgreSQL)
    query: async (sql, params) => {
      const activePool = getPool();
      const result = await activePool.query(sql, params);
      // Kembalikan format [rows, fields] agar kompatibel dengan pola kode saat ini:
      //   const [rows] = await db.query(...)
      return [result.rows, result.fields];
    },

    withTransaction: async (handler) => {
      const client = await getPool().connect();
      try {
        await client.query('BEGIN');
        // Bungkus client agar punya interface yang sama dengan pool (query + execute)
        const connection = {
          query:   (sql, params) => client.query(sql, params).then((r) => [r.rows, r.fields]),
          execute: (sql, params) => client.query(sql, params).then((r) => [r.rows, r.fields]),
        };
        const result = await handler(connection);
        await client.query('COMMIT');
        return result;
      } catch (error) {
        await client.query('ROLLBACK');
        throw error;
      } finally {
        client.release();
      }
    },

    runMigrations: async () => {
      const activePool = getPool();
      const schema = await readFile(SCHEMA_PATH, 'utf8');
      await activePool.query(schema);
      return { applied: true, file: 'src/db/schema.sql' };
    },

    close: async () => {
      if (!pool) return;
      await pool.end();
      pool = null;
    },
  });
}
