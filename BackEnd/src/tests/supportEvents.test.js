import assert from 'node:assert/strict';
import { describe, it } from 'node:test';
import {
  createSupportComplaint,
  listAdminSupportAudit,
  listManagerSupportEvents,
  updateAdminSosEvent,
} from '../services/supportService.js';
import { updateAdminComplaint } from '../services/adminService.js';

describe('support event workflows', () => {
  it('creates a complaint and notifies active Admin and Manager accounts', async () => {
    const statements = [];
    const db = {
      query: async () => [[{ id: 7 }], []],
      withTransaction: async (callback) => callback({
        execute: async (sql) => {
          statements.push(sql);
          if (sql.includes('INSERT INTO complaints')) {
            return [[{ id: 41, status: 'OPEN', created_at: new Date('2026-12-19T00:00:00Z') }], []];
          }
          if (sql.includes('INSERT INTO audit_logs')) return [[], []];
          if (sql.includes("role = 'admin'")) return [[{ id: 1 }], []];
          if (sql.includes("role = 'manager'")) return [[{ id: 2 }, { id: 3 }], []];
          throw new Error(`Unexpected SQL: ${sql}`);
        },
      }),
    };

    const result = await createSupportComplaint({
      db,
      req: {
        auth: { userId: 'customer-public-id', role: 'customer' },
        body: { category: 'Pembayaran', description: 'Pembayaran belum tercatat.' },
      },
    });

    assert.equal(result.status, 201);
    assert.equal(result.data.status, 'OPEN');
    assert.equal(result.data.adminNotificationsCreated, 1);
    assert.ok(statements.some((sql) => sql.includes("role = 'manager'")));
  });

  it('updates SOS status and sends a notification to the reporter', async () => {
    const statements = [];
    const db = {
      withTransaction: async (callback) => callback({
        execute: async (sql) => {
          statements.push(sql);
          if (sql.includes('SELECT id, user_id, status, resolution_note, assigned_admin_id FROM sos_events')) {
            return [[{ id: 12, user_id: 7, status: 'OPEN', resolution_note: null, assigned_admin_id: null }], []];
          }
          if (sql.includes('SELECT id FROM users')) return [[{ id: 99 }], []];
          if (sql.includes('UPDATE sos_events')) {
            return [[{ id: 12, status: 'RESOLVED', resolution_note: 'Sudah ditindaklanjuti.', updated_at: new Date() }], []];
          }
          if (sql.includes('INSERT INTO audit_logs') || sql.includes('INSERT INTO notifications')) return [[], []];
          throw new Error(`Unexpected SQL: ${sql}`);
        },
      }),
    };

    const result = await updateAdminSosEvent({
      db,
      req: {
        params: { id: '12' },
        auth: { userId: 'admin-public-id' },
        body: { status: 'RESOLVED', resolutionNote: 'Sudah ditindaklanjuti.' },
      },
    });

    assert.equal(result.data.status, 'RESOLVED');
    assert.equal(result.data.resolutionNote, 'Sudah ditindaklanjuti.');
    assert.ok(statements.some((sql) => sql.includes('INSERT INTO notifications')));
    assert.ok(statements.some((sql) => sql.includes('INSERT INTO audit_logs')));
  });

  it('resolves a complaint with an audit record and reporter notification', async () => {
    const statements = [];
    const db = {
      withTransaction: async (callback) => callback({
        execute: async (sql) => {
          statements.push(sql);
          if (sql.includes('SELECT id, complainant_id, status, resolution_note')) {
            return [[{ id: 41, complainant_id: 7, status: 'IN_PROGRESS', resolution_note: null }], []];
          }
          if (sql.includes('UPDATE complaints')) {
            return [[{ id: 41, status: 'RESOLVED', resolution_note: 'Dana sudah dikembalikan.', updated_at: new Date() }], []];
          }
          if (sql.includes('SELECT id FROM users')) return [[{ id: 99 }], []];
          if (sql.includes('INSERT INTO audit_logs') || sql.includes('INSERT INTO notifications')) return [[], []];
          throw new Error(`Unexpected SQL: ${sql}`);
        },
      }),
    };

    const result = await updateAdminComplaint({
      db,
      req: {
        params: { id: '41' },
        auth: { userId: 'admin-public-id' },
        body: { status: 'RESOLVED', resolutionNote: 'Dana sudah dikembalikan.' },
      },
    });

    assert.equal(result.data.status, 'RESOLVED');
    assert.equal(result.data.resolutionNote, 'Dana sudah dikembalikan.');
    assert.ok(statements.some((sql) => sql.includes('INSERT INTO notifications')));
    assert.ok(statements.some((sql) => sql.includes('INSERT INTO audit_logs')));
  });

  it('returns Manager summaries without reporter names, coordinates, or complaint text', async () => {
    const results = [
      [[{ total: '2', open: '1' }], []],
      [[{ id: 12, public_id: 'ORD-12', reporter_role: 'customer', status: 'OPEN', created_at: new Date() }], []],
      [[{ total: '3', open: '2' }], []],
      [[{ id: 41, public_id: null, reporter_role: 'driver', subject: 'Pembayaran', body: 'private detail', status: 'OPEN', created_at: new Date() }], []],
    ];
    const db = { query: async () => results.shift() };
    const result = await listManagerSupportEvents({ db, req: { validated: { query: { page: 1, limit: 20 } } } });

    assert.equal(result.meta.totals.openSosEvents, 1);
    assert.equal(result.meta.totals.openComplaints, 2);
    assert.equal(result.data.complaints[0].subject, 'Pembayaran');
    assert.equal('body' in result.data.complaints[0], false);
    assert.equal('reporterName' in result.data.sosEvents[0], false);
    assert.equal('latitude' in result.data.sosEvents[0], false);
  });

  it('assigns a complaint to the acting Admin and records the assignment in audit history', async () => {
    const calls = [];
    const db = { withTransaction: async (callback) => callback({ execute: async (sql, params) => {
      calls.push({ sql, params });
      if (sql.includes('SELECT id, complainant_id')) return [[{ id: 41, complainant_id: 7, status: 'OPEN', resolution_note: null, assigned_admin_id: null }], []];
      if (sql.includes('SELECT id FROM users')) return [[{ id: 99 }], []];
      if (sql.includes('UPDATE complaints')) return [[{ id: 41, status: 'OPEN', resolution_note: null, assigned_admin_id: 99, updated_at: new Date() }], []];
      if (sql.includes('INSERT INTO audit_logs')) return [[], []];
      throw new Error(`Unexpected SQL: ${sql}`);
    } }) };
    const result = await updateAdminComplaint({ db, req: { params: { id: '41' }, auth: { userId: 'admin-public-id' }, body: { assignedToMe: true } } });
    assert.equal(result.data.assignedAdminId, '99');
    const auditCall = calls.find((call) => call.sql.includes('INSERT INTO audit_logs'));
    assert.ok(auditCall);
    assert.match(auditCall.params[2], /"assignedAdminId":99/);
  });

  it('loads a bounded audit timeline for an Admin support case', async () => {
    const db = { query: async (_sql, params) => {
      assert.deepEqual(params, ['sos_event', '12']);
      return [[{ action: 'SOS_CREATED', actor_role: 'customer', actor_name: 'Pelanggan', metadata: {}, created_at: new Date() }], []];
    } };
    const result = await listAdminSupportAudit({ db, req: { params: { kind: 'sos-events', id: '12' } } });
    assert.equal(result.data[0].action, 'SOS_CREATED');
    assert.equal(result.data[0].actorName, 'Pelanggan');
  });
});
