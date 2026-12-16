import assert from 'node:assert/strict';
import { randomBytes } from 'node:crypto';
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
      sid: 'sess-contract',
      accountStatus: 'ACTIVE',
      ...overrides,
    },
    TEST_SECRET
  );
}

describe('API contracts, input validation, and TD/CR-001 gate enforcement', () => {
  let server;
  let baseUrl;

  before(async () => {
    const config = loadEnv({
      NODE_ENV: 'test',
      PORT: '0',
      API_PREFIX: '/api/v1',
      JWT_ACCESS_SECRET: TEST_SECRET,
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

  it('GET /services returns 4 official service codes marked unavailable until DB/rules ready', async () => {
    const token = makeToken();
    const res = await fetch(`${baseUrl}/api/v1/services`, {
      headers: { Authorization: `Bearer ${token}` },
    });
    const body = await res.json();

    assert.equal(res.status, 200);
    assert.deepEqual(
      body.data.map((s) => s.code),
      ['OJEK', 'MOBIL', 'FOOD', 'DELIVERY']
    );
    assert.ok(body.data.every((s) => s.isOfficial === true && s.isAvailableForNewOrders === false));
  });

  it('GET /support/config returns null fields without fake emergency numbers before TD-22', async () => {
    const token = makeToken();
    const res = await fetch(`${baseUrl}/api/v1/support/config`, {
      headers: { Authorization: `Bearer ${token}` },
    });
    const body = await res.json();

    assert.equal(res.status, 200);
    assert.equal(body.data.isConfigured, false);
    assert.equal(body.data.emergencyNumber, null);
    assert.equal(body.data.supportChannel.type, null);
    assert.equal(body.data.supportChannel.contactValue, null);
  });

  it('enforces Idempotency-Key, CASH-only (TD-34), and no client fare on POST /orders', async () => {
    const token = makeToken();
    const validPayload = {
      serviceId: '1',
      estimateRef: 'est-1',
      paymentMethod: 'CASH',
      pickup: { address: 'Jl. Pemuda No. 10', lat: -7.6701, lng: 109.6543 },
      dropoff: { address: 'Alun-Alun Kebumen', lat: -7.6685, lng: 109.6512 },
    };

    const missingKeyRes = await fetch(`${baseUrl}/api/v1/orders`, {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${token}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(validPayload),
    });
    assert.equal(missingKeyRes.status, 400);
    assert.equal((await missingKeyRes.json()).error.code, 'MISSING_IDEMPOTENCY_KEY');

    const nonCashRes = await fetch(`${baseUrl}/api/v1/orders`, {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${token}`,
        'Content-Type': 'application/json',
        'Idempotency-Key': 'idem-1',
      },
      body: JSON.stringify({ ...validPayload, paymentMethod: 'QRIS' }),
    });
    assert.equal(nonCashRes.status, 422);
    assert.equal((await nonCashRes.json()).error.code, 'PAYMENT_METHOD_NOT_SUPPORTED');

    const clientPriceRes = await fetch(`${baseUrl}/api/v1/orders`, {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${token}`,
        'Content-Type': 'application/json',
        'Idempotency-Key': 'idem-2',
      },
      body: JSON.stringify({ ...validPayload, tarif: 1000 }),
    });
    assert.equal(clientPriceRes.status, 422);
    assert.equal((await clientPriceRes.json()).error.code, 'VALIDATION_ERROR');

    const samePointRes = await fetch(`${baseUrl}/api/v1/orders`, {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${token}`,
        'Content-Type': 'application/json',
        'Idempotency-Key': 'idem-3',
      },
      body: JSON.stringify({ ...validPayload, dropoff: validPayload.pickup }),
    });
    assert.equal(samePointRes.status, 422);
    assert.equal((await samePointRes.json()).error.code, 'SAME_PICKUP_AND_DROPOFF');

    const gatedRes = await fetch(`${baseUrl}/api/v1/orders`, {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${token}`,
        'Content-Type': 'application/json',
        'Idempotency-Key': 'idem-4',
      },
      body: JSON.stringify(validPayload),
    });
    assert.equal(gatedRes.status, 501);
    assert.equal((await gatedRes.json()).error.code, 'FEATURE_GATED_TBD');
  });

  it('blocks cash-confirm (TD-14), DRIVER_ARRIVED (TD-13), and in-app complaints (TD-21)', async () => {
    const driverToken = makeToken({
      sub: '201',
      role: ROLES.DRIVER,
      clientType: CLIENT_TYPES.DRIVER_APP,
      driverId: '201',
      driverVerificationStatus: 'APPROVED',
    });
    const customerToken = makeToken();

    const cashConfirmRes = await fetch(`${baseUrl}/api/v1/orders/1001/payment/cash-confirm`, {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${driverToken}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({ confirmedAmount: 12000 }),
    });
    assert.equal(cashConfirmRes.status, 501);
    assert.equal((await cashConfirmRes.json()).error.code, 'CASH_CONFIRMATION_NOT_ENABLED');

    const arrivedRes = await fetch(`${baseUrl}/api/v1/orders/1001/events`, {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${driverToken}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({ event: 'DRIVER_ARRIVED', version: 1 }),
    });
    assert.equal(arrivedRes.status, 501);
    assert.equal((await arrivedRes.json()).error.code, 'FEATURE_GATED_TBD');

    const complaintRes = await fetch(`${baseUrl}/api/v1/orders/1001/complaints`, {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${customerToken}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({ category: 'TARIF', description: 'Kendala jarak perjalanan.' }),
    });
    assert.equal(complaintRes.status, 403);
    assert.equal((await complaintRes.json()).error.code, 'COMPLAINT_SUBMISSION_NOT_ENABLED');
  });

  it('validates vehicle/document uploads and blocks CR-001 endpoints with 422 RULES_NOT_CONFIGURED', async () => {
    const driverToken = makeToken({
      sub: '201',
      role: ROLES.DRIVER,
      clientType: CLIENT_TYPES.DRIVER_APP,
      driverId: '201',
      driverVerificationStatus: 'APPROVED',
    });
    const customerToken = makeToken();
    const managerToken = makeToken({
      sub: '401',
      role: ROLES.MANAGER,
      clientType: CLIENT_TYPES.MANAGER_WEB,
    });

    const mismatchVehicleRes = await fetch(`${baseUrl}/api/v1/drivers/me/vehicles`, {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${driverToken}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        serviceCode: 'OJEK',
        vehicleType: 'MOBIL',
        brandModel: 'Toyota Avanza',
        plateNumber: 'AA1234XY',
        stnkNumber: 'STNK-12345',
      }),
    });
    assert.equal(mismatchVehicleRes.status, 422);

    const publicUrlDocRes = await fetch(`${baseUrl}/api/v1/drivers/me/documents`, {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${driverToken}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        documentType: 'KTP',
        documentNumber: '3305010101900001',
        fileUrl: 'https://public.example.invalid/ktp.jpg',
      }),
    });
    assert.equal(publicUrlDocRes.status, 422);

    const foodRes = await fetch(`${baseUrl}/api/v1/orders/food`, {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${customerToken}`,
        'Content-Type': 'application/json',
        'Idempotency-Key': 'food-idem-1',
      },
      body: '{}',
    });
    assert.equal(foodRes.status, 422);
    assert.equal((await foodRes.json()).error.code, 'RULES_NOT_CONFIGURED');

    const promosRes = await fetch(`${baseUrl}/api/v1/promos`, {
      headers: { Authorization: `Bearer ${customerToken}` },
    });
    assert.equal(promosRes.status, 422);
    assert.equal((await promosRes.json()).error.code, 'RULES_NOT_CONFIGURED');

    const mgrPromosRes = await fetch(
      `${baseUrl}/api/v1/manager/reports/promotions?from=2026-12-01T00:00:00.000Z&to=2026-12-04T23:59:59.999Z`,
      {
        headers: { Authorization: `Bearer ${managerToken}` },
      }
    );
    assert.equal(mgrPromosRes.status, 422);
    assert.equal((await mgrPromosRes.json()).error.code, 'RULES_NOT_CONFIGURED');
  });
});
