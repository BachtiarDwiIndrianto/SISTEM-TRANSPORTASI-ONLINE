import assert from 'node:assert/strict';
import { EventEmitter } from 'node:events';
import http from 'node:http';
import { after, before, describe, it } from 'node:test';
import { createApp } from '../app.js';
import { loadEnv } from '../config/env.js';
import { errorHandler } from '../middlewares/errorHandler.js';
import { createRequestLogger, safeLogPath } from '../middlewares/requestLogger.js';

const SAFE_REQUEST_ID = /^[A-Za-z0-9._-]{1,128}$/;

describe('Phase 7B health, readiness, environment, and observability', () => {
  let server;
  let baseUrl;

  before(async () => {
    const config = loadEnv({
      NODE_ENV: 'test',
      PORT: '0',
      API_PREFIX: '/api/v1',
      CORS_ALLOWED_ORIGINS: 'http://localhost:5173',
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

  it('GET /health reports process liveness only, without dependency claims', async () => {
    const res = await fetch(`${baseUrl}/health`);
    const body = await res.json();

    assert.equal(res.status, 200);
    assert.equal(body.data.status, 'ok');
    assert.equal(body.data.service, 'ojek-online-backend');
    assert.equal(body.data.checks, undefined);
    assert.equal(body.data.database, undefined);
    assert.equal(body.data.integrations, undefined);
    assert.ok(typeof body.meta.requestId === 'string' && body.meta.requestId.length > 0);
  });

  it('GET /ready returns an honest fail-closed readiness report', async () => {
    const res = await fetch(`${baseUrl}/ready`);
    const body = await res.json();

    assert.equal(res.status, 503);
    assert.equal(body.data.status, 'not_ready');
    assert.equal(body.data.ready, false);
    assert.ok(body.data.reasons.includes('DATABASE_INACTIVE'));
    assert.ok(body.data.reasons.includes('INTEGRATIONS_INACTIVE'));

    assert.equal(body.data.checks.database.active, false);
    assert.deepEqual(body.data.checks.database.gates, ['TD-16', 'TD-17']);

    assert.equal(body.data.checks.integrations.active, 1);
    assert.equal(body.data.checks.integrations.total, 4);
    assert.ok(body.data.checks.integrations.providers.filter((provider) => provider.name !== 'storage').every((provider) => provider.active === false));
    assert.equal(body.data.checks.integrations.providers.find((provider) => provider.name === 'storage')?.active, true);
    assert.ok(body.data.checks.integrations.providers.filter((provider) => provider.name !== 'storage').every((provider) => provider.isStub === true));
    assert.equal(body.data.checks.integrations.providers.find((provider) => provider.name === 'storage')?.isStub, false);

    assert.equal(body.data.checks.migration.toolConfigured, false);
    assert.equal(body.data.checks.migration.executionAvailable, false);
    assert.deepEqual(body.data.checks.migration.planErrors, []);
    assert.ok(body.data.checks.migration.pendingDecisions.includes('TD-16'));
    assert.ok(body.data.checks.migration.pendingDecisions.includes('TD-17'));
  });

  it('GET /api/v1/ready uses the same readiness contract and request ID header', async () => {
    const res = await fetch(`${baseUrl}/api/v1/ready`, {
      headers: { 'X-Request-Id': 'req-ready-check' },
    });
    const body = await res.json();

    assert.equal(res.status, 503);
    assert.equal(body.data.ready, false);
    assert.equal(body.meta.requestId, 'req-ready-check');
    assert.equal(res.headers.get('x-request-id'), 'req-ready-check');
  });

  it('keeps valid request IDs and replaces unsafe ones', async () => {
    const valid = await fetch(`${baseUrl}/health`, {
      headers: { 'X-Request-Id': 'req-valid-123' },
    });
    assert.equal(valid.headers.get('x-request-id'), 'req-valid-123');

    const invalid = await fetch(`${baseUrl}/health`, {
      headers: { 'X-Request-Id': 'bad id<script>' },
    });
    const body = await invalid.json();
    assert.match(invalid.headers.get('x-request-id'), SAFE_REQUEST_ID);
    assert.notEqual(invalid.headers.get('x-request-id'), 'bad id<script>');
    assert.equal(body.meta.requestId, invalid.headers.get('x-request-id'));
  });

  it('rejects oversized payloads with a standard error envelope', async () => {
    const res = await fetch(`${baseUrl}/api/v1/health`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ data: 'x'.repeat(8 * 1024 * 1024) }),
    });
    const body = await res.json();

    assert.equal(res.status, 413);
    assert.equal(body.error.code, 'PAYLOAD_TOO_LARGE');
    assert.ok(typeof body.requestId === 'string');
  });

  it('strips query strings and fragments from logged paths', () => {
    assert.equal(safeLogPath('/api/v1', '/orders?token=secret#fragment'), '/api/v1/orders');
    assert.equal(safeLogPath('', ''), '/');
    const longPath = safeLogPath('', `/${'a'.repeat(300)}`);
    assert.ok(longPath.length <= 259);
    assert.ok(longPath.endsWith('...'));
  });

  it('logs only method, path, status, role, and request ID for a request', () => {
    const lines = [];
    const logger = createRequestLogger({ enabled: true, log: (line) => lines.push(line) });
    const req = {
      requestId: 'req-log-1',
      method: 'GET',
      baseUrl: '/api/v1',
      path: '/payments?password=secret&token=abc',
      auth: { role: 'customer' },
    };
    const res = new EventEmitter();
    res.statusCode = 200;

    logger(req, res, () => {});
    res.emit('finish');

    assert.equal(lines.length, 1);
    assert.equal(lines[0].includes('secret'), false);
    assert.equal(lines[0].includes('abc'), false);
    const entry = JSON.parse(lines[0]);
    assert.equal(entry.path, '/api/v1/payments');
    assert.equal(entry.requestId, 'req-log-1');
    assert.equal(entry.actorRole, 'customer');
    assert.equal(entry.statusCode, 200);
    assert.equal(entry.method, 'GET');
  });

  it('does not leak an unexpected error message or stack to logs or clients', () => {
    const captured = [];
    const originalError = console.error;
    console.error = (line) => captured.push(String(line));

    try {
      const req = { requestId: 'req-error-1' };
      const res = {
        headersSent: false,
        statusCode: 0,
        status(code) {
          this.statusCode = code;
          return this;
        },
        json(payload) {
          this.payload = payload;
          return this;
        },
      };

      errorHandler(new Error('password=supersecret at internal line 42'), req, res, () => {});

      assert.equal(res.statusCode, 500);
      assert.equal(res.payload.error.code, 'INTERNAL_SERVER_ERROR');
      assert.equal(JSON.stringify(res.payload).includes('supersecret'), false);
      assert.equal(captured.length, 1);
      assert.equal(captured[0].includes('supersecret'), false);
      assert.equal(JSON.parse(captured[0]).errorName, 'Error');
    } finally {
      console.error = originalError;
    }
  });

  it('rejects invalid environment values with safe messages', () => {
    assert.throws(() => loadEnv({ DB_ENABLED: 'true' }), /DB_ENABLED=true is not allowed/);
    assert.throws(() => loadEnv({ DB_ENABLED: 'maybe' }), /Invalid boolean value for DB_ENABLED/);
    assert.throws(() => loadEnv({ NODE_ENV: 'staging' }), /Invalid NODE_ENV value/);
    assert.throws(() => loadEnv({ LOG_LEVEL: 'loud' }), /Invalid LOG_LEVEL value/);
    assert.throws(() => loadEnv({ API_PREFIX: 'api v1' }), /Invalid API_PREFIX value/);
    assert.throws(() => loadEnv({ API_PREFIX: '/api/v1/' }), /Invalid API_PREFIX value/);
    assert.throws(
      () => loadEnv({ CORS_ALLOWED_ORIGINS: '*' }),
      /must not contain a wildcard/
    );
    assert.throws(
      () => loadEnv({ CORS_ALLOWED_ORIGINS: 'not-a-url' }),
      /Invalid CORS_ALLOWED_ORIGINS entry/
    );
    assert.throws(() => loadEnv({ RATE_LIMIT_MAX: '0' }), /Invalid RATE_LIMIT_MAX value/);
    assert.throws(() => loadEnv({ DB_PORT: '70000' }), /Invalid DB_PORT value/);
    assert.throws(() => loadEnv({ JWT_ACCESS_SECRET: 'short-secret' }), /JWT_ACCESS_SECRET/);
    assert.throws(() => loadEnv({ MAP_PROVIDER: 'google' }), /MAP_PROVIDER="google" is not allowed/);
    assert.throws(
      () => loadEnv({ OTP_PROVIDER: 'twilio' }),
      /Twilio OTP requires a valid account SID, auth token, and sender or messaging service SID/
    );
    const fcmConfig = loadEnv({ PUSH_PROVIDER: 'fcm' });
    assert.equal(fcmConfig.integrations.pushProvider, 'fcm');
    assert.equal(fcmConfig.integrations.fcmProjectId, '');
    assert.throws(
      () => loadEnv({ STORAGE_PROVIDER: 's3' }),
      /STORAGE_PROVIDER="s3" is not allowed/
    );
  });

  it('requires production JWT secrets and never exposes database credentials', () => {
    assert.throws(
      () =>
        loadEnv({
          NODE_ENV: 'production',
          JWT_ACCESS_SECRET: '',
          JWT_REFRESH_SECRET: '',
        }),
      /Production requires JWT_ACCESS_SECRET and JWT_REFRESH_SECRET/
    );

    const config = loadEnv({
      NODE_ENV: 'test',
      DB_USER: 'should-not-be-read',
      DB_PASSWORD: 'should-not-be-read',
    });
    assert.deepEqual(Object.keys(config.db), ['enabled', 'ssl', 'host', 'port', 'name']);
    assert.equal(JSON.stringify(config).includes('should-not-be-read'), false);
    assert.equal(config.db.enabled, false);
  });
});
