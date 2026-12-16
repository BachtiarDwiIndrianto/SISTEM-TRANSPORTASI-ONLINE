import assert from 'node:assert/strict';
import http from 'node:http';
import { after, before, describe, it } from 'node:test';
import { createApp } from '../app.js';
import { loadEnv } from '../config/env.js';

describe('Backend foundation & health check', () => {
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
        const address = server.address();
        baseUrl = `http://127.0.0.1:${address.port}`;
        resolve();
      });
    });
  });

  after(async () => {
    await new Promise((resolve) => server.close(resolve));
  });

  it('GET /health returns 200 with standard envelope and security headers', async () => {
    const res = await fetch(`${baseUrl}/health`);
    const body = await res.json();

    assert.equal(res.status, 200);
    assert.equal(body.data.status, 'ok');
    assert.equal(body.data.service, 'ojek-online-backend');
    assert.ok(typeof body.meta.requestId === 'string' && body.meta.requestId.length > 0);
    assert.equal(res.headers.get('x-request-id'), body.meta.requestId);
    assert.equal(res.headers.get('x-content-type-options'), 'nosniff');
    assert.equal(res.headers.get('x-powered-by'), null);
  });

  it('GET /api/v1/health preserves incoming X-Request-Id', async () => {
    const res = await fetch(`${baseUrl}/api/v1/health`, {
      headers: { 'X-Request-Id': 'req-phase1-check' },
    });
    const body = await res.json();

    assert.equal(res.status, 200);
    assert.equal(body.meta.requestId, 'req-phase1-check');
    assert.equal(res.headers.get('x-request-id'), 'req-phase1-check');
  });

  it('returns 404 standard error envelope for unknown routes', async () => {
    const res = await fetch(`${baseUrl}/api/v1/unknown-route`);
    const body = await res.json();

    assert.equal(res.status, 404);
    assert.equal(body.error.code, 'NOT_FOUND');
    assert.ok(typeof body.requestId === 'string');
  });

  it('returns 400 INVALID_JSON when request body has malformed JSON', async () => {
    const res = await fetch(`${baseUrl}/api/v1/health`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: '{"bad":',
    });
    const body = await res.json();

    assert.equal(res.status, 400);
    assert.equal(body.error.code, 'INVALID_JSON');
    assert.ok(typeof body.requestId === 'string');
  });

  it('allows configured CORS origin and blocks unapproved origin', async () => {
    const allowedRes = await fetch(`${baseUrl}/health`, {
      headers: { Origin: 'http://localhost:5173' },
    });
    assert.equal(allowedRes.status, 200);
    assert.equal(allowedRes.headers.get('access-control-allow-origin'), 'http://localhost:5173');

    const deniedRes = await fetch(`${baseUrl}/health`, {
      headers: { Origin: 'http://evil.example.invalid' },
    });
    const deniedBody = await deniedRes.json();
    assert.equal(deniedRes.status, 403);
    assert.equal(deniedBody.error.code, 'CORS_ORIGIN_DENIED');
  });
});
