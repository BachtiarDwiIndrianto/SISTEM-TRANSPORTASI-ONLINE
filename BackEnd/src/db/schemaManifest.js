import { PHASE0_GATES } from '../config/constants.js';

export const CORE_TABLES = Object.freeze([
  'users',
  'drivers',
  'vehicles',
  'driver_documents',
  'services',
  'promos',
  'orders',
  'driver_locations',
  'payments',
  'driver_earnings',
  'complaints',
]);

// Proposed supporting tables from TECHNICAL_PLAN §7.2 / DATABASE.md §F.2 awaiting TD-16.
export const PROPOSED_SUPPORTING_TABLES = Object.freeze([
  'order_offers',
  'order_status_history',
  'audit_logs',
  'otp_challenges',
  'user_sessions',
  'notifications',
  'support_configs',
]);

// Proposed CR-001 tables from DATABASE.md §CR-001 awaiting CR001-TBD & TD-16 approval.
export const PROPOSED_CR001_TABLES = Object.freeze([
  'merchants',
  'menu_items',
  'food_orders',
  'food_order_items',
  'shipment_details',
  'promo_redemptions',
]);

// Deferred tables are excluded from CORE_TABLES and from executable batches until their TD gates close.
export const DEFERRED_TABLES = Object.freeze([
  Object.freeze({ name: 'ratings', status: 'INACTIVE_MVP', gate: 'TD-21' }),
  Object.freeze({ name: 'activity_flags', status: 'TBD', gate: 'TD-32' }),
  Object.freeze({ name: 'payment_attempts', status: 'TBD_PHASE_2', gate: 'TD-34' }),
  Object.freeze({ name: 'manager_reports', status: 'PROPOSED_OPTIONAL', gate: 'TD-23' }),
  Object.freeze({ name: 'service_pricing_versions', status: 'PROPOSED_OPTIONAL', gate: 'TD-11' }),
]);

export const DB_CONVENTIONS = Object.freeze({
  rdbms: 'mysql',
  recommendedVersions: ['8.0', '8.4'],
  engine: 'InnoDB',
  charset: 'utf8mb4',
  collation: 'utf8mb4_unicode_ci',
  timestampFormat: 'DATETIME(3) UTC',
  primaryKeyCandidate: 'BIGINT UNSIGNED AUTO_INCREMENT',
  moneyType: 'DECIMAL(12,2)',
  coordinateType: 'DECIMAL(10,7)',
  statusColumnApproach: 'VARCHAR(32) + CHECK',
  td16Status: 'PROPOSED',
  td17Status: 'TBD',
  gates: PHASE0_GATES.DATABASE_DDL,
});

export function getSchemaManifest() {
  return {
    conventions: DB_CONVENTIONS,
    coreTables: CORE_TABLES,
    proposedSupportingTables: PROPOSED_SUPPORTING_TABLES,
    proposedCr001Tables: PROPOSED_CR001_TABLES,
    deferredTables: DEFERRED_TABLES,
    ddlExecutionAllowed: false,
  };
}
