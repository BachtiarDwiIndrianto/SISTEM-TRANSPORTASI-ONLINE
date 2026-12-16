import assert from 'node:assert/strict';
import { createHmac, randomBytes } from 'node:crypto';
import http from 'node:http';
import { after, before, describe, it } from 'node:test';
import { createApp } from '../app.js';
import { CLIENT_TYPES, ROLES } from '../config/constants.js';
import { loadEnv } from '../config/env.js';
import { createRateLimiter } from '../middlewares/rateLimiter.js';
import { signHs256Jwt, verifyHs256Jwt } from '../utils/jwt.js';

const TEST_SECRET = randomBytes(32).toString('base64url');

function encode(value) {
  return Buffer.from(JSON.stringify(value)).toString('base64url');
}

function createRawJwt(payload, secret = TEST_SECRET, header = { alg: 'HS256', typ: 'JWT' }) {
  const signingInput = `${encode(header)}.${encode(payload)}`;
  const signature = createHmac('sha256', secret).update(signingInput).digest('base64url');
  return `${signingInput}.${signature}`;
}

describe('Security review regressions: JWT claims, requestId sanitization, rate limiter bounds, and strict validation', () => {
  let server;
  let baseUrl;

  before(async () => {
    const config = loadEnv({
      NODE_ENV: 'test',
      PORT: '0',
      API_PREFIX: '/api/v1',
      JWT_ACCESS_SECRET: TEST_SECRET,
      JWT_ISSUER: 'ojek-online-api',
      JWT_AUDIENCE: 'ojek-online-clients',
    });
    const app = createApp(config);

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

  it('verifies JWT issuer, audience, and nbf when configured', () => {
    const validToken = signHs256Jwt(
      { sub: '1', role: ROLES.CUSTOMER },
      TEST_SECRET,
      { issuer: 'ojek-online-api', audience: 'ojek-online-clients' }
    );
    assert.equal(
      verifyHs256Jwt(validToken, TEST_SECRET, {
        issuer: 'ojek-online-api',
        audience: 'ojek-online-clients',
      }).valid,
      true
    );

    const wrongIss = verifyHs256Jwt(validToken, TEST_SECRET, {
      issuer: 'other-issuer',
      audience: 'ojek-online-clients',
    });
    assert.equal(wrongIss.valid, false);
    assert.equal(wrongIss.reason, 'TOKEN_INVALID_ISSUER');

    const wrongAud = verifyHs256Jwt(validToken, TEST_SECRET, {
      issuer: 'ojek-online-api',
      audience: 'other-audience',
    });
    assert.equal(wrongAud.valid, false);
    assert.equal(wrongAud.reason, 'TOKEN_INVALID_AUDIENCE');

    const futureToken = signHs256Jwt(
      { sub: '1', nbf: Math.floor(Date.now() / 1000) + 600 },
      TEST_SECRET
    );
    const nbfResult = verifyHs256Jwt(futureToken, TEST_SECRET);
    assert.equal(nbfResult.valid, false);
    assert.equal(nbfResult.reason, 'TOKEN_NOT_YET_VALID');
  });

  it('rejects invalid JWT signatures, algorithms, malformed segments, and oversized tokens', () => {
    const validToken = signHs256Jwt({ sub: '1' }, TEST_SECRET);
    const [header, payload, signature] = validToken.split('.');
    const changedSignature = Buffer.from(signature, 'base64url');
    changedSignature[0] ^= 1;
    const tamperedToken = `${header}.${payload}.${changedSignature.toString('base64url')}`;
    assert.equal(verifyHs256Jwt(tamperedToken, TEST_SECRET).reason, 'TOKEN_INVALID_SIGNATURE');
    assert.equal(
      verifyHs256Jwt(createRawJwt({ sub: '1', exp: 4_000_000_000 }, TEST_SECRET, { alg: 'none', typ: 'JWT' }), TEST_SECRET).reason,
      'TOKEN_UNSUPPORTED_ALG'
    );
    assert.equal(verifyHs256Jwt(`${header}.${payload}.***`, TEST_SECRET).valid, false);
    assert.equal(verifyHs256Jwt('a'.repeat(16 * 1024 + 1), TEST_SECRET).reason, 'TOKEN_MALFORMED');
  });

  it('requires valid expiration and rejects expired, future-activation, and malformed time claims', () => {
    const now = Math.floor(Date.now() / 1000);
    assert.equal(verifyHs256Jwt(createRawJwt({ sub: '1' }), TEST_SECRET).reason, 'TOKEN_EXPIRED');
    assert.equal(verifyHs256Jwt(createRawJwt({ sub: '1', exp: now - 1 }), TEST_SECRET).reason, 'TOKEN_EXPIRED');
    assert.equal(
      verifyHs256Jwt(createRawJwt({ sub: '1', exp: now + 600, nbf: now + 600 }), TEST_SECRET).reason,
      'TOKEN_NOT_YET_VALID'
    );
    assert.equal(
      verifyHs256Jwt(createRawJwt({ sub: '1', exp: now + 600, nbf: 'soon' }), TEST_SECRET).reason,
      'TOKEN_NOT_YET_VALID'
    );
  });

  it('rejects unsafe secrets in environment config and signing', () => {
    for (const weakSecret of [
      'short-secret',
      'x'.repeat(64),
      'change-me',
      '12345678901234567890123456789012',
      'abcd'.repeat(8),
    ]) {
      assert.throws(() => loadEnv({ JWT_ACCESS_SECRET: weakSecret }), /JWT_ACCESS_SECRET/);
      assert.throws(() => signHs256Jwt({ sub: '1' }, weakSecret), /JWT secret/);
      assert.equal(verifyHs256Jwt('a.b.c', weakSecret).reason, 'SECRET_INSECURE');
    }
    assert.throws(() => loadEnv({ JWT_REFRESH_SECRET: 'short-secret' }), /JWT_REFRESH_SECRET/);
    assert.equal(loadEnv({ JWT_ACCESS_SECRET: '', JWT_REFRESH_SECRET: '' }).auth.accessSecret, '');
  });

  it('keeps signing claims consistent with verification policy', () => {
    const options = {
      issuer: 'ojek-online-api',
      audience: 'ojek-online-clients',
      expiresInSeconds: 300,
    };
    const token = signHs256Jwt({ sub: '1' }, TEST_SECRET, options);
    const verified = verifyHs256Jwt(token, TEST_SECRET, options);
    assert.equal(verified.valid, true);
    assert.equal(verified.payload.iss, options.issuer);
    assert.equal(verified.payload.aud, options.audience);
    assert.throws(
      () => signHs256Jwt({ sub: '1', iss: 'wrong' }, TEST_SECRET, options),
      /issuer conflicts/
    );
    assert.throws(
      () => signHs256Jwt({ sub: '1', aud: 'wrong' }, TEST_SECRET, options),
      /audience conflicts/
    );
    assert.throws(() => signHs256Jwt({ sub: '1' }, TEST_SECRET, { expiresInSeconds: 0 }), /expiresInSeconds/);
    assert.throws(
      () => signHs256Jwt({ sub: '1', exp: 1, nbf: 0 }, TEST_SECRET),
      /future NumericDate/
    );
  });

  it('rejects tokens missing required sid, clientType, accountStatus=ACTIVE, or mismatched X-Client-Type', async () => {
    const missingSid = signHs256Jwt(
      {
        sub: '101',
        role: ROLES.CUSTOMER,
        clientType: CLIENT_TYPES.CUSTOMER_APP,
        accountStatus: 'ACTIVE',
      },
      TEST_SECRET,
      { issuer: 'ojek-online-api', audience: 'ojek-online-clients' }
    );
    const resSid = await fetch(`${baseUrl}/api/v1/customers/me`, {
      headers: { Authorization: `Bearer ${missingSid}` },
    });
    assert.equal(resSid.status, 401);

    const missingAccountStatus = signHs256Jwt(
      {
        sub: '101',
        role: ROLES.CUSTOMER,
        clientType: CLIENT_TYPES.CUSTOMER_APP,
        sid: 'sess-1',
      },
      TEST_SECRET,
      { issuer: 'ojek-online-api', audience: 'ojek-online-clients' }
    );
    const resStatus = await fetch(`${baseUrl}/api/v1/customers/me`, {
      headers: { Authorization: `Bearer ${missingAccountStatus}` },
    });
    assert.equal(resStatus.status, 403);
    assert.equal((await resStatus.json()).error.code, 'ACCOUNT_INACTIVE');

    const validToken = signHs256Jwt(
      {
        sub: '101',
        role: ROLES.CUSTOMER,
        clientType: CLIENT_TYPES.CUSTOMER_APP,
        sid: 'sess-1',
        accountStatus: 'ACTIVE',
      },
      TEST_SECRET,
      { issuer: 'ojek-online-api', audience: 'ojek-online-clients' }
    );
    const resMismatchHeader = await fetch(`${baseUrl}/api/v1/customers/me`, {
      headers: {
        Authorization: `Bearer ${validToken}`,
        'X-Client-Type': CLIENT_TYPES.ADMIN_WEB,
      },
    });
    assert.equal(resMismatchHeader.status, 403);
    assert.equal((await resMismatchHeader.json()).error.code, 'CLIENT_TYPE_FORBIDDEN');
  });

  it('sanitizes malformed or oversized X-Request-Id headers instead of echoing or throwing', async () => {
    const res = await fetch(`${baseUrl}/health`, {
      headers: { 'X-Request-Id': 'bad request id with spaces and $chars!' },
    });
    const body = await res.json();
    assert.equal(res.status, 200);
    assert.notEqual(body.meta.requestId, 'bad request id with spaces and $chars!');
    assert.match(body.meta.requestId, /^[0-9a-f-]{36}$/);
  });

  it('rejects SQLi sortBy payloads and incomplete document upload metadata', async () => {
    const adminToken = signHs256Jwt(
      {
        sub: '301',
        role: ROLES.ADMIN,
        clientType: CLIENT_TYPES.ADMIN_WEB,
        sid: 'sess-admin',
        accountStatus: 'ACTIVE',
      },
      TEST_SECRET,
      { issuer: 'ojek-online-api', audience: 'ojek-online-clients' }
    );
    const customerToken = signHs256Jwt(
      {
        sub: '101',
        role: ROLES.CUSTOMER,
        clientType: CLIENT_TYPES.CUSTOMER_APP,
        sid: 'sess-cust',
        accountStatus: 'ACTIVE',
      },
      TEST_SECRET,
      { issuer: 'ojek-online-api', audience: 'ojek-online-clients' }
    );
    const driverToken = signHs256Jwt(
      {
        sub: '201',
        role: ROLES.DRIVER,
        clientType: CLIENT_TYPES.DRIVER_APP,
        sid: 'sess-drv',
        accountStatus: 'ACTIVE',
      },
      TEST_SECRET,
      { issuer: 'ojek-online-api', audience: 'ojek-online-clients' }
    );

    const sqliPromosRes = await fetch(
      `${baseUrl}/api/v1/promos?sortBy=id;DROP+TABLE+users`,
      { headers: { Authorization: `Bearer ${customerToken}` } }
    );
    assert.equal(sqliPromosRes.status, 422);
    assert.equal((await sqliPromosRes.json()).error.code, 'VALIDATION_ERROR');

    const incompleteDocRes = await fetch(`${baseUrl}/api/v1/drivers/me/documents`, {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${driverToken}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        documentType: 'KTP',
        documentNumber: '3305010101900001',
      }),
    });
    assert.equal(incompleteDocRes.status, 422);

    const mgrWritePromoRes = await fetch(`${baseUrl}/api/v1/manager/reports/promotions`, {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${adminToken}`,
        'Content-Type': 'application/json',
      },
      body: '{}',
    });
    assert.equal(mgrWritePromoRes.status, 403);
  });

  it('caps in-memory rate limiter buckets when distinct keys exceed maxBuckets', () => {
    const limiter = createRateLimiter({ windowMs: 60_000, maxRequests: 2, maxBuckets: 2 });
    const headers = {};
    const fakeRes = { setHeader: (k, v) => { headers[k] = v; } };
    let nextCalls = 0;

    limiter({ ip: '10.0.0.1', baseUrl: '/a', path: '/1' }, fakeRes, () => { nextCalls += 1; });
    limiter({ ip: '10.0.0.2', baseUrl: '/a', path: '/2' }, fakeRes, () => { nextCalls += 1; });
    limiter({ ip: '10.0.0.3', baseUrl: '/a', path: '/3' }, fakeRes, () => { nextCalls += 1; });

    assert.equal(nextCalls, 3);
    assert.equal(headers['X-RateLimit-Remaining'], '1');
  });
});
