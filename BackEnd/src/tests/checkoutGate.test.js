import assert from 'node:assert/strict';
import test from 'node:test';

import { createCheckoutEstimate } from '../services/checkoutService.js';

function request(config) {
  return {
    db: {},
    req: { app: { locals: { config } }, auth: { userId: 'customer-1', role: 'customer' }, body: { serviceCode: 'DELIVERY' } },
  };
}

test('database checkout remains behind the pilot gate', async () => {
  const config = {
    isProduction: false,
    runtime: { allowCr001PilotActivation: false, allowFoodDeliveryCheckout: true },
    integrations: { mapProvider: 'osrm', mapRoutingBaseUrl: 'http://127.0.0.1:5000' },
  };

  await assert.rejects(
    () => createCheckoutEstimate(request(config)),
    { code: 'CR001_PILOT_NOT_READY', statusCode: 503 },
  );
});

test('database checkout requires provider credentials', async () => {
  const config = {
    isProduction: false,
    runtime: { allowCr001PilotActivation: true, allowFoodDeliveryCheckout: true },
    integrations: {
      mapProvider: 'osrm',
      mapRoutingBaseUrl: 'http://127.0.0.1:5000',
      paymentProvider: 'midtrans',
      midtransServerKey: '',
      midtransNotificationSecret: '',
      midtransMaxAttempts: 3,
    },
  };

  await assert.rejects(
    () => createCheckoutEstimate(request(config)),
    { code: 'PAYMENT_PROVIDER_NOT_CONFIGURED', statusCode: 503 },
  );
});
