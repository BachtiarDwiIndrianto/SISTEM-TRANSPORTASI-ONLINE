import assert from 'node:assert/strict';
import http from 'node:http';
import { describe, it } from 'node:test';
import express from 'express';
import { loadEnv } from '../config/env.js';
import { SERVICE_CODES, PHASE0_GATES } from '../config/constants.js';
import { createIntegrationRegistry } from '../integrations/index.js';
import { createRateLimiter } from '../middlewares/rateLimiter.js';
import { validateRequest } from '../middlewares/validate.js';
import {
  createCr001BlockedHandler,
  createTbdFeatureHandler,
} from '../middlewares/gatedFeature.js';
import { errorHandler } from '../middlewares/errorHandler.js';
import { requestIdMiddleware } from '../middlewares/requestId.js';

describe('Phase 0 configuration, stubs, and foundation middlewares', () => {
  it('loads default non-secret Phase 0 environment config', () => {
    const config = loadEnv({ PORT: '4010', DB_ENABLED: 'false' });
    assert.equal(config.port, 4010);
    assert.equal(config.db.enabled, false);
    assert.equal(config.integrations.mapProvider, 'stub');
    assert.equal(config.integrations.otpProvider, 'stub');
    assert.equal(config.integrations.pushProvider, 'stub');
    assert.equal(config.integrations.storageProvider, 'local_private');
    assert.deepEqual(SERVICE_CODES, ['OJEK', 'MOBIL', 'FOOD', 'DELIVERY']);
    assert.deepEqual(PHASE0_GATES.DATABASE_DDL, ['TD-16', 'TD-17']);
  });

  it('rejects invalid PORT and DB_ENABLED values', () => {
    assert.throws(() => loadEnv({ PORT: '99999' }), /Invalid PORT/);
    assert.throws(() => loadEnv({ DB_ENABLED: 'maybe' }), /Invalid boolean/);
  });

  it('keeps external integrations gated and enables private local document storage', async () => {
    const config = loadEnv({ NODE_ENV: 'test' });
    const registry = createIntegrationRegistry(config);
    const summary = registry.getStatusSummary();

    for (const key of ['maps', 'otp', 'notifications']) {
      assert.equal(summary[key].active, false);
      assert.equal(summary[key].isStub, true);
      assert.match(summary[key].statusLabel, /BELUM AKTIF/);
    }
    assert.equal(summary.storage.active, true);
    assert.equal(summary.storage.isStub, false);

    await assert.rejects(() => registry.maps.estimateRoute(), {
      code: 'INTEGRATION_NOT_ACTIVE',
      statusCode: 501,
    });
    await assert.rejects(() => registry.otp.sendOtp(), {
      code: 'INTEGRATION_NOT_ACTIVE',
      statusCode: 501,
    });
  });

  it('enforces rate limiter, validation, and gated feature envelopes', async () => {
    const app = express();
    app.use(requestIdMiddleware);
    app.use(express.json());
    app.post(
      '/test/validate',
      validateRequest({
        body: (body) =>
          body && typeof body.code === 'string'
            ? { valid: true, value: body }
            : { valid: false, errors: [{ field: 'code', message: 'code wajib diisi.' }] },
      }),
      (_req, res) => res.status(200).json({ ok: true })
    );
    app.get('/test/limited', createRateLimiter({ windowMs: 60_000, maxRequests: 1 }), (_req, res) =>
      res.status(200).json({ ok: true })
    );
    app.post('/test/tbd', createTbdFeatureHandler({ gateId: 'TD-14', featureName: 'cash-confirm' }));
    app.get(
      '/test/cr001',
      createCr001BlockedHandler({ gateIds: ['CR001-TBD-01'], featureName: 'Makanan' })
    );
    app.use(errorHandler);

    let server;
    let baseUrl;
    await new Promise((resolve) => {
      server = http.createServer(app);
      server.listen(0, '127.0.0.1', () => {
        baseUrl = `http://127.0.0.1:${server.address().port}`;
        resolve();
      });
    });

    try {
      const invalidRes = await fetch(`${baseUrl}/test/validate`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: '{}',
      });
      const invalidBody = await invalidRes.json();
      assert.equal(invalidRes.status, 422);
      assert.equal(invalidBody.error.code, 'VALIDATION_ERROR');

      const firstLimitRes = await fetch(`${baseUrl}/test/limited`);
      assert.equal(firstLimitRes.status, 200);
      const secondLimitRes = await fetch(`${baseUrl}/test/limited`);
      const secondLimitBody = await secondLimitRes.json();
      assert.equal(secondLimitRes.status, 429);
      assert.equal(secondLimitBody.error.code, 'RATE_LIMIT_EXCEEDED');

      const tbdRes = await fetch(`${baseUrl}/test/tbd`, { method: 'POST' });
      const tbdBody = await tbdRes.json();
      assert.equal(tbdRes.status, 501);
      assert.equal(tbdBody.error.code, 'FEATURE_GATED_TBD');

      const crRes = await fetch(`${baseUrl}/test/cr001`);
      const crBody = await crRes.json();
      assert.equal(crRes.status, 422);
      assert.equal(crBody.error.code, 'RULES_NOT_CONFIGURED');
    } finally {
      await new Promise((resolve) => server.close(resolve));
    }
  });
});
