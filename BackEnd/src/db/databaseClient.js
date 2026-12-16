import { readFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import mysql from 'mysql2/promise';
import { AppError } from '../middlewares/errorHandler.js';
import { PHASE0_GATES } from '../config/constants.js';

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
      pool = mysql.createPool({
        host: dbConfig.host ?? '127.0.0.1',
        port: dbConfig.port ?? 3306,
        user: process.env.DB_USER || 'root',
        password: process.env.DB_PASSWORD || '',
        database: dbConfig.name ?? 'ojek_online_dev',
        waitForConnections: true,
        connectionLimit: 10,
        namedPlaceholders: true,
        multipleStatements: true,
        charset: 'utf8mb4',
        timezone: 'Z',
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
      port: dbConfig.port ?? 3306,
      database: dbConfig.name ?? 'ojek_online_dev',
      gates: PHASE0_GATES.DATABASE_DDL,
      statusLabel: dbConfig.enabled
        ? '[AKTIF - RUNTIME LOKAL]'
        : '[BELUM AKTIF - MENUNGGU TD-16 & TD-17]',
    }),
    query: async (sql, params) => {
      const activePool = getPool();
      if (params === undefined) return activePool.query(sql);
      return activePool.execute(sql, params);
    },
    withTransaction: async (handler) => {
      const connection = await getPool().getConnection();
      try {
        await connection.beginTransaction();
        const result = await handler(connection);
        await connection.commit();
        return result;
      } catch (error) {
        await connection.rollback();
        throw error;
      } finally {
        connection.release();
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
