import { AppError } from '../middlewares/errorHandler.js';
import { PHASE0_GATES } from '../config/constants.js';

export function createDatabaseClient(config) {
  const dbConfig = config?.db ?? { enabled: false };

  function assertDatabaseReady() {
    if (!dbConfig.enabled) {
      throw new AppError(
        501,
        'DATABASE_NOT_ACTIVE',
        'Koneksi database dan migrasi belum diaktifkan sambil menunggu persetujuan TD-16 dan TD-17.',
        [{ gates: PHASE0_GATES.DATABASE_DDL, active: false }]
      );
    }
    throw new AppError(
      501,
      'MIGRATION_TOOL_NOT_CONFIGURED',
      'Driver MySQL dan migration tool belum dikonfigurasi (TD-17).',
      [{ gates: PHASE0_GATES.DATABASE_DDL, active: false }]
    );
  }

  return Object.freeze({
    isEnabled: () => Boolean(dbConfig.enabled),
    getStatus: () => ({
      active: false,
      enabledInEnv: Boolean(dbConfig.enabled),
      host: dbConfig.host ?? '127.0.0.1',
      port: dbConfig.port ?? 3306,
      database: dbConfig.name ?? 'ojek_online_dev',
      gates: PHASE0_GATES.DATABASE_DDL,
      statusLabel: '[BELUM AKTIF - MENUNGGU TD-16 & TD-17]',
    }),
    query: async () => assertDatabaseReady(),
    withTransaction: async () => assertDatabaseReady(),
    runMigrations: async () => assertDatabaseReady(),
  });
}
