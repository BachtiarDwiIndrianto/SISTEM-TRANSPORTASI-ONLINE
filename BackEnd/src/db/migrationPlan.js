import { AppError } from '../middlewares/errorHandler.js';
import { PHASE0_GATES } from '../config/constants.js';
import {
  CORE_TABLES,
  DEFERRED_TABLES,
  PROPOSED_CR001_TABLES,
  PROPOSED_SUPPORTING_TABLES,
} from './schemaManifest.js';

const CR001_GATES = Object.freeze(
  Array.from({ length: 11 }, (_, index) => `CR001-TBD-${String(index + 1).padStart(2, '0')}`)
);

const PHASE0_GATE_IDS = Object.values(PHASE0_GATES)
  .flat()
  .filter((gate) => gate !== 'CR001-TBD-01..11');

export const KNOWN_GATES = Object.freeze([
  ...new Set([...PHASE0_GATE_IDS, 'TD-27', ...CR001_GATES]),
]);

const KNOWN_GATE_SET = new Set(KNOWN_GATES);
const DEFERRED_TABLE_NAMES = new Set(DEFERRED_TABLES.map((table) => table.name));

export const MIGRATION_BATCHES = Object.freeze([
  Object.freeze({
    batch: '0001_core_and_customer_foundation',
    phase: 'Tahap 0 / 1A',
    tables: Object.freeze([
      'users',
      'otp_challenges',
      'user_sessions',
      'services',
      'promos',
      'orders',
      'payments',
      'payment_attempts',
      'order_status_history',
      'notifications',
      'support_configs',
      'audit_logs',
    ]),
    requiredGates: Object.freeze(['TD-16', 'TD-17']),
    executed: false,
  }),
  Object.freeze({
    batch: '0002_driver_vehicles_documents_tracking',
    phase: 'Tahap 1B',
    tables: Object.freeze([
      'drivers',
      'vehicles',
      'driver_documents',
      'order_offers',
      'driver_locations',
      'driver_earnings',
    ]),
    requiredGates: Object.freeze(['TD-16', 'TD-17', 'TD-27', 'TD-36']),
    executed: false,
  }),
  Object.freeze({
    batch: '0003_admin_complaints_and_indexes',
    phase: 'Tahap 1C',
    tables: Object.freeze(['complaints', 'order_ratings']),
    requiredGates: Object.freeze(['TD-16', 'TD-17', 'TD-21']),
    executed: false,
  }),
  Object.freeze({
    batch: '0004_manager_reporting_views',
    phase: 'Tahap 1D',
    tables: Object.freeze([]),
    requiredGates: Object.freeze(['TD-16', 'TD-17', 'TD-23']),
    executed: false,
  }),
  Object.freeze({
    batch: '0005_cr001_and_phase2_deferred',
    phase: 'CR-001 / Fase 2',
    tables: Object.freeze([...PROPOSED_CR001_TABLES]),
    requiredGates: Object.freeze(['TD-16', 'TD-17', ...CR001_GATES]),
    executed: false,
  }),
]);

function findBatch(batchName) {
  return MIGRATION_BATCHES.find((entry) => entry.batch === batchName) ?? null;
}

function collectPendingDecisions() {
  const seen = new Set();
  const pending = [];
  for (const batch of MIGRATION_BATCHES) {
    for (const gate of batch.requiredGates) {
      if (seen.has(gate)) continue;
      seen.add(gate);
      pending.push(gate);
    }
  }
  return pending;
}

function collectPlanErrors() {
  const errors = [];
  const batchNames = new Set();

  for (const batch of MIGRATION_BATCHES) {
    if (batchNames.has(batch.batch)) {
      errors.push(`Duplicate batch name: ${batch.batch}.`);
    }
    batchNames.add(batch.batch);

    for (const gate of batch.requiredGates) {
      if (!KNOWN_GATE_SET.has(gate)) {
        errors.push(`Unknown gate ${gate} in batch ${batch.batch}.`);
      }
    }
    for (const table of batch.tables) {
      if (DEFERRED_TABLE_NAMES.has(table)) {
        errors.push(`Deferred table ${table} must not appear in batch ${batch.batch}.`);
      }
    }
  }

  return errors;
}

export function evaluateMigrationRequest({ batch, approvedGates } = {}) {
  const approvalList = approvedGates ?? [];
  const result = {
    batch: typeof batch === 'string' ? batch : null,
    approvedGates: Array.isArray(approvalList) ? [...approvalList] : [],
    missingGates: [],
    unknownGates: [],
    unregisteredGates: [],
    planErrors: collectPlanErrors(),
    blockers: [],
    toolConfigured: false,
    executionAllowed: false,
    batchDefinition: null,
  };

  if (!result.batch) {
    result.blockers.push('MIGRATION_BATCH_REQUIRED');
    return result;
  }

  const definition = findBatch(result.batch);
  if (!definition) {
    result.blockers.push('MIGRATION_BATCH_UNKNOWN');
    return result;
  }

  result.batchDefinition = {
    batch: definition.batch,
    phase: definition.phase,
    tables: definition.tables,
    requiredGates: definition.requiredGates,
    executed: definition.executed,
  };

  if (!Array.isArray(approvalList)) {
    result.blockers.push('MIGRATION_APPROVALS_INVALID');
    return result;
  }

  result.unknownGates = result.approvedGates.filter((gate) => !KNOWN_GATE_SET.has(gate));
  result.unregisteredGates = result.approvedGates.filter(
    (gate) => KNOWN_GATE_SET.has(gate) && !definition.requiredGates.includes(gate)
  );
  result.missingGates = definition.requiredGates.filter(
    (gate) => !result.approvedGates.includes(gate)
  );

  if (result.planErrors.length > 0) {
    result.blockers.push('MIGRATION_PLAN_INVALID');
  }
  if (result.unknownGates.length > 0) {
    result.blockers.push('MIGRATION_APPROVAL_UNKNOWN');
  }
  if (result.unregisteredGates.length > 0) {
    result.blockers.push('MIGRATION_APPROVAL_NOT_REGISTERED');
  }
  if (result.missingGates.length > 0) {
    result.blockers.push('MIGRATION_BLOCKED_BY_GATE');
  }
  result.blockers.push('MIGRATION_TOOL_NOT_CONFIGURED');

  return result;
}

const BLOCKER_MESSAGES = Object.freeze({
  MIGRATION_BATCH_REQUIRED: [501, 'Batch migrasi wajib ditentukan.'],
  MIGRATION_BATCH_UNKNOWN: [501, 'Batch migrasi tidak dikenal.'],
  MIGRATION_APPROVALS_INVALID: [501, 'Daftar gate yang disetujui harus berupa array.'],
  MIGRATION_APPROVAL_UNKNOWN: [501, 'Daftar gate memuat gate yang tidak dikenal.'],
  MIGRATION_APPROVAL_NOT_REGISTERED: [
    501,
    'Daftar gate memuat gate yang tidak terdaftar pada batch yang diminta.',
  ],
  MIGRATION_PLAN_INVALID: [500, 'Rencana migrasi memuat gate atau tabel yang tidak konsisten.'],
  MIGRATION_BLOCKED_BY_GATE: [
    501,
    'Eksekusi migrasi diblokir sampai seluruh gate batch disetujui.',
  ],
  MIGRATION_TOOL_NOT_CONFIGURED: [501, 'Migration tool belum dikonfigurasi (TD-17).'],
});

export function assertMigrationAllowed(request = {}) {
  const result = evaluateMigrationRequest(request);
  const blocker = result.blockers[0];

  if (!blocker) {
    return result;
  }

  const [statusCode, message] = BLOCKER_MESSAGES[blocker];
  throw new AppError(statusCode, blocker, message, [
    {
      batch: result.batch,
      missingGates: result.missingGates,
      unknownGates: result.unknownGates,
      unregisteredGates: result.unregisteredGates,
      planErrors: result.planErrors,
      toolConfigured: result.toolConfigured,
      executionAllowed: result.executionAllowed,
    },
  ]);
}

export function getMigrationPlanStatus() {
  return {
    migrationToolConfigured: false,
    migrationExecutionAllowed: false,
    ddlExecutionAllowed: false,
    totalCoreTables: CORE_TABLES.length,
    totalProposedSupportingTables: PROPOSED_SUPPORTING_TABLES.length,
    totalProposedCr001Tables: PROPOSED_CR001_TABLES.length,
    pendingDecisions: collectPendingDecisions(),
    knownGates: KNOWN_GATES,
    planErrors: collectPlanErrors(),
    batches: MIGRATION_BATCHES,
    deferredTables: DEFERRED_TABLES,
  };
}
