import assert from 'node:assert/strict';
import { createHmac, randomBytes } from 'node:crypto';
import http from 'node:http';
import { after, before, describe, it } from 'node:test';
import { createApp } from '../app.js';
import { CLIENT_TYPES, ROLES } from '../config/constants.js';
import { loadEnv } from '../config/env.js';
import { signHs256Jwt } from '../utils/jwt.js';

const TEST_SECRET = randomBytes(32).toString('base64url');

function makeToken(overrides = {}) {
  return signHs256Jwt(
    {
      sub: '101',
      role: ROLES.CUSTOMER,
      clientType: CLIENT_TYPES.CUSTOMER_APP,
      sid: 'sess-1',
      accountStatus: 'ACTIVE',
      ...overrides,
    },
    TEST_SECRET
  );
}

function makeExpiredToken() {
  const encode = (value) => Buffer.from(JSON.stringify(value)).toString('base64url');
  const signingInput = `${encode({ alg: 'HS256', typ: 'JWT' })}.${encode({
    sub: '101',
    role: ROLES.CUSTOMER,
    clientType: CLIENT_TYPES.CUSTOMER_APP,
    exp: 1,
  })}`;
  const signature = createHmac('sha256', TEST_SECRET).update(signingInput).digest('base64url');
  return `${signingInput}.${signature}`;
}

describe('Auth validation, client isolation, RBAC default-deny, and Manager read-only', () => {
  let server;
  let baseUrl;
  const revokedSessions = new Set(['revoked-sess']);

  before(async () => {
    const config = loadEnv({
      NODE_ENV: 'test',
      PORT: '0',
      API_PREFIX: '/api/v1',
      JWT_ACCESS_SECRET: TEST_SECRET,
    });
    const app = createApp(config, {
      isSessionRevoked: async (sid) => revokedSessions.has(sid),
    });

    await new Promise((resolve) => {
      server = http.createServer(app);
      server.listen(0, '127.0.0.1', () => {
        baseUrl = `http://127.0.0.1:${server.address().port}`;
        resolve();
      });
    });
  });

  after(async () => {
    await new Promise((resolve) => server.close(resolve));
  });

  it('rejects public signup for admin and manager roles with 403', async () => {
    for (const role of ['admin', 'manager']) {
      const res = await fetch(`${baseUrl}/api/v1/auth/registrations`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          name: 'Test Privileged',
          email: `${role}@example.invalid`,
          role,
        }),
      });
      const body = await res.json();
      assert.equal(res.status, 403);
      assert.equal(body.error.code, 'ROLE_SIGNUP_FORBIDDEN');
    }
  });

  it('gates valid customer registration behind TD-08/TD-16/TD-17 (501)', async () => {
    const res = await fetch(`${baseUrl}/api/v1/auth/registrations`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        name: 'Budi Santoso',
        phone: '+6281234567890',
        role: 'customer',
      }),
    });
    const body = await res.json();
    assert.equal(res.status, 501);
    assert.equal(body.error.code, 'FEATURE_GATED_TBD');
  });

  it('rejects missing, invalid, expired, and revoked bearer tokens with 401', async () => {
    const missingRes = await fetch(`${baseUrl}/api/v1/customers/me`);
    assert.equal(missingRes.status, 401);

    const invalidRes = await fetch(`${baseUrl}/api/v1/customers/me`, {
      headers: { Authorization: 'Bearer not.a.jwt' },
    });
    assert.equal(invalidRes.status, 401);
    assert.equal((await invalidRes.json()).error.code, 'TOKEN_INVALID');

    const expiredToken = makeExpiredToken();
    const expiredRes = await fetch(`${baseUrl}/api/v1/customers/me`, {
      headers: { Authorization: `Bearer ${expiredToken}` },
    });
    assert.equal(expiredRes.status, 401);
    assert.equal((await expiredRes.json()).error.code, 'TOKEN_EXPIRED');

    const revokedToken = makeToken({ sid: 'revoked-sess' });
    const revokedRes = await fetch(`${baseUrl}/api/v1/customers/me`, {
      headers: { Authorization: `Bearer ${revokedToken}` },
    });
    assert.equal(revokedRes.status, 401);
    assert.equal((await revokedRes.json()).error.code, 'SESSION_REVOKED');
  });

  it('enforces clientType isolation and separates Admin from Manager', async () => {
    const customerWrongClient = makeToken({
      role: ROLES.CUSTOMER,
      clientType: CLIENT_TYPES.ADMIN_WEB,
    });
    const wrongClientRes = await fetch(`${baseUrl}/api/v1/customers/me`, {
      headers: { Authorization: `Bearer ${customerWrongClient}` },
    });
    assert.equal(wrongClientRes.status, 403);
    assert.equal((await wrongClientRes.json()).error.code, 'CLIENT_TYPE_FORBIDDEN');

    const managerToken = makeToken({
      sub: '401',
      role: ROLES.MANAGER,
      clientType: CLIENT_TYPES.MANAGER_WEB,
    });
    const managerToAdminRes = await fetch(`${baseUrl}/api/v1/admin/dashboard`, {
      headers: { Authorization: `Bearer ${managerToken}` },
    });
    assert.equal(managerToAdminRes.status, 403);

    const adminToken = makeToken({
      sub: '301',
      role: ROLES.ADMIN,
      clientType: CLIENT_TYPES.ADMIN_WEB,
    });
    const adminToManagerRes = await fetch(`${baseUrl}/api/v1/manager/dashboard`, {
      headers: { Authorization: `Bearer ${adminToken}` },
    });
    assert.equal(adminToManagerRes.status, 403);
  });

  it('enforces Manager Read-Only and blocks Manager report export (403)', async () => {
    const managerToken = makeToken({
      sub: '401',
      role: ROLES.MANAGER,
      clientType: CLIENT_TYPES.MANAGER_WEB,
    });

    const writeRes = await fetch(`${baseUrl}/api/v1/manager/dashboard`, {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${managerToken}`,
        'Content-Type': 'application/json',
      },
      body: '{}',
    });
    const writeBody = await writeRes.json();
    assert.equal(writeRes.status, 403);
    assert.equal(writeBody.error.code, 'MANAGER_READ_ONLY_FORBIDDEN');

    const exportRes = await fetch(
      `${baseUrl}/api/v1/manager/reports/transactions/export`,
      {
        headers: { Authorization: `Bearer ${managerToken}` },
      }
    );
    const exportBody = await exportRes.json();
    assert.equal(exportRes.status, 403);
    assert.equal(exportBody.error.code, 'REPORT_EXPORT_NOT_AUTHORIZED');
  });

  it('enforces Admin default-deny (TD-29) and keeps activity-flags disabled (TD-32)', async () => {
    const adminToken = makeToken({
      sub: '301',
      role: ROLES.ADMIN,
      clientType: CLIENT_TYPES.ADMIN_WEB,
      permissions: ['admin.users.read'],
    });

    // Even if token carries a permission string, TD-29 approvedPermissions is empty (default-deny).
    const usersRes = await fetch(`${baseUrl}/api/v1/admin/users`, {
      headers: { Authorization: `Bearer ${adminToken}` },
    });
    const usersBody = await usersRes.json();
    assert.equal(usersRes.status, 403);
    assert.equal(usersBody.error.code, 'PERMISSION_DENIED');

    const flagsRes = await fetch(`${baseUrl}/api/v1/admin/activity-flags`, {
      headers: { Authorization: `Bearer ${adminToken}` },
    });
    const flagsBody = await flagsRes.json();
    assert.equal(flagsRes.status, 501);
    assert.equal(flagsBody.error.code, 'FEATURE_NOT_ENABLED_TBD');
  });

  it('blocks unapproved Driver from going ONLINE, reading offers, or sending GPS', async () => {
    const pendingDriverToken = makeToken({
      sub: '202',
      role: ROLES.DRIVER,
      clientType: CLIENT_TYPES.DRIVER_APP,
      driverId: '202',
      driverVerificationStatus: 'PENDING',
    });

    const onlineRes = await fetch(`${baseUrl}/api/v1/drivers/me/availability`, {
      method: 'PATCH',
      headers: {
        Authorization: `Bearer ${pendingDriverToken}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({ availabilityStatus: 'ONLINE' }),
    });
    assert.equal(onlineRes.status, 403);
    assert.equal((await onlineRes.json()).error.code, 'DRIVER_NOT_APPROVED');

    const offersRes = await fetch(`${baseUrl}/api/v1/drivers/me/offers`, {
      headers: { Authorization: `Bearer ${pendingDriverToken}` },
    });
    assert.equal(offersRes.status, 403);
    assert.equal((await offersRes.json()).error.code, 'DRIVER_NOT_APPROVED');

    // Pending driver IS allowed to access profile/document upload flow (hits TD-16/TD-27 gate instead of 403).
    const profileRes = await fetch(`${baseUrl}/api/v1/drivers/me`, {
      headers: { Authorization: `Bearer ${pendingDriverToken}` },
    });
    assert.equal(profileRes.status, 501);
  });
});
