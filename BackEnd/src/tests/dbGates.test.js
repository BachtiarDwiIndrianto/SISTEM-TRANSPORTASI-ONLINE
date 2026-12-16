import assert from 'node:assert/strict';
import { describe, it } from 'node:test';
import { loadEnv } from '../config/env.js';
import { createDatabaseClient } from '../db/databaseClient.js';
import {
  KNOWN_GATES,
  MIGRATION_BATCHES,
  assertMigrationAllowed,
  evaluateMigrationRequest,
  getMigrationPlanStatus,
} from '../db/migrationPlan.js';
import { CORE_TABLES, DEFERRED_TABLES, getSchemaManifest } from '../db/schemaManifest.js';
import { redactSensitiveData, buildAuditEntry } from '../utils/audit.js';

const RATINGS = 'ratings';

describe('Database manifest, migration batch gates, and audit redaction', () => {
  it('exposes 11 executable core tables, 7 supporting tables, and blocks DDL execution', () => {
    const manifest = getSchemaManifest();
    assert.equal(manifest.coreTables.length, 11);
    assert.equal(manifest.proposedSupportingTables.length, 7);
    assert.equal(manifest.proposedCr001Tables.length, 6);
    assert.equal(manifest.ddlExecutionAllowed, false);
    assert.deepEqual(manifest.conventions.gates, ['TD-16', 'TD-17']);
    assert.equal(CORE_TABLES.includes(RATINGS), false);
  });

  it('treats ratings as deferred-only with TD-21 and never as an executable core table', () => {
    const ratings = DEFERRED_TABLES.find((table) => table.name === RATINGS);
    assert.ok(ratings);
    assert.equal(ratings.status, 'INACTIVE_MVP');
    assert.equal(ratings.gate, 'TD-21');
    assert.equal(CORE_TABLES.includes(RATINGS), false);
    assert.equal(
      MIGRATION_BATCHES.some((batch) => batch.tables.includes(RATINGS)),
      false
    );
  });

  it('reports migration tool and execution as explicitly unavailable', () => {
    const status = getMigrationPlanStatus();
    assert.equal(status.migrationToolConfigured, false);
    assert.equal(status.migrationExecutionAllowed, false);
    assert.equal(status.ddlExecutionAllowed, false);
    assert.deepEqual(status.planErrors, []);
    assert.ok(status.pendingDecisions.includes('TD-16'));
    assert.ok(status.pendingDecisions.includes('TD-17'));
    assert.ok(status.pendingDecisions.includes('TD-21'));
    assert.ok(status.pendingDecisions.length > 2);
    assert.equal(new Set(status.pendingDecisions).size, status.pendingDecisions.length);
    assert.ok(status.batches.every((batch) => batch.executed === false));
  });

  it('aggregates every batch required gate into pendingDecisions', () => {
    const status = getMigrationPlanStatus();
    const expected = new Set();
    for (const batch of MIGRATION_BATCHES) {
      for (const gate of batch.requiredGates) expected.add(gate);
    }
    assert.deepEqual(new Set(status.pendingDecisions), expected);
    assert.equal(status.pendingDecisions.length, expected.size);
  });

  it('rejects unknown, unregistered, or missing gates and keeps the tool blocker', () => {
    assert.throws(() => assertMigrationAllowed(), {
      code: 'MIGRATION_BATCH_REQUIRED',
      statusCode: 501,
    });
    assert.throws(() => assertMigrationAllowed({ batch: '9999_unknown' }), {
      code: 'MIGRATION_BATCH_UNKNOWN',
      statusCode: 501,
    });
    assert.throws(
      () =>
        assertMigrationAllowed({
          batch: '0001_core_and_customer_foundation',
          approvedGates: ['TD-16', 'TD-17', 'TD-99'],
        }),
      { code: 'MIGRATION_APPROVAL_UNKNOWN', statusCode: 501 }
    );
    assert.throws(
      () =>
        assertMigrationAllowed({
          batch: '0001_core_and_customer_foundation',
          approvedGates: ['TD-16', 'TD-17', 'TD-21'],
        }),
      { code: 'MIGRATION_APPROVAL_NOT_REGISTERED', statusCode: 501 }
    );
    assert.throws(
      () =>
        assertMigrationAllowed({
          batch: '0001_core_and_customer_foundation',
          approvedGates: ['TD-16', 'TD-17', 'TD-07'],
        }),
      { code: 'MIGRATION_APPROVAL_NOT_REGISTERED', statusCode: 501 }
    );
    assert.throws(
      () =>
        assertMigrationAllowed({
          batch: '0001_core_and_customer_foundation',
          approvedGates: ['TD-16'],
        }),
      { code: 'MIGRATION_BLOCKED_BY_GATE', statusCode: 501 }
    );
    assert.throws(
      () =>
        assertMigrationAllowed({
          batch: '0001_core_and_customer_foundation',
          approvedGates: ['TD-16', 'TD-17'],
        }),
      { code: 'MIGRATION_TOOL_NOT_CONFIGURED', statusCode: 501 }
    );
  });

  it('fails closed for the retired approval flags and malformed approval lists', () => {
    assert.throws(() => assertMigrationAllowed({ td16Approved: true, td17Approved: true }), {
      code: 'MIGRATION_BATCH_REQUIRED',
    });
    assert.throws(
      () =>
        assertMigrationAllowed({
          batch: '0001_core_and_customer_foundation',
          approvedGates: 'TD-16',
        }),
      { code: 'MIGRATION_APPROVALS_INVALID' }
    );
    const result = evaluateMigrationRequest({
      batch: '0001_core_and_customer_foundation',
      approvedGates: ['TD-16', 'TD-17'],
    });
    assert.equal(result.executionAllowed, false);
    assert.equal(result.toolConfigured, false);
    assert.deepEqual(result.missingGates, []);
    assert.ok(result.blockers.includes('MIGRATION_TOOL_NOT_CONFIGURED'));
  });

  it('only registers gates that exist in the known gate registry', () => {
    for (const batch of MIGRATION_BATCHES) {
      for (const gate of batch.requiredGates) {
        assert.ok(KNOWN_GATES.includes(gate), `${gate} must be registered`);
      }
    }
  });

  it('prevents query/transaction/migration execution when DB_ENABLED=false', async () => {
    const config = loadEnv({ NODE_ENV: 'test', DB_ENABLED: 'false' });
    const db = createDatabaseClient(config);

    assert.equal(db.isEnabled(), false);
    assert.equal(db.getStatus().active, false);

    await assert.rejects(() => db.query('SELECT 1'), {
      code: 'DATABASE_NOT_ACTIVE',
      statusCode: 501,
    });
    await assert.rejects(() => db.withTransaction(async () => {}), {
      code: 'DATABASE_NOT_ACTIVE',
      statusCode: 501,
    });
    await assert.rejects(() => db.runMigrations(), {
      code: 'DATABASE_NOT_ACTIVE',
      statusCode: 501,
    });
  });

  it('redacts sensitive credential, OTP, and identity document fields in audit entries', () => {
    const entry = buildAuditEntry({
      requestId: 'req-audit-1',
      actorId: '301',
      actorRole: 'admin',
      action: 'DOCUMENT_FILE_ACCESSED',
      targetType: 'driver_document',
      targetId: '401',
      metadata: {
        password: 'secret',
        otp: '123456',
        documentNumber: '3305010101900001',
        stnkNumber: 'STNK-9988',
        safeNote: 'Verified document image',
      },
    });

    assert.equal(entry.metadata.password, '[REDACTED]');
    assert.equal(entry.metadata.otp, '[REDACTED]');
    assert.equal(entry.metadata.documentNumber, '[REDACTED]');
    assert.equal(entry.metadata.stnkNumber, '[REDACTED]');
    assert.equal(entry.metadata.safeNote, 'Verified document image');

    const nested = redactSensitiveData([{ refreshToken: 'tok-123', ok: true }]);
    assert.equal(nested[0].refreshToken, '[REDACTED]');
    assert.equal(nested[0].ok, true);
  });
});
