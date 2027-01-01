import assert from 'node:assert/strict';
import test from 'node:test';

import {
  resolveCheckoutPaymentMethod,
  setLocalMockPaymentResult,
  startLocalMockPayment,
} from '../services/checkoutService.js';

function context(config, body = {}) {
  const db = {
    withTransaction: async () => {
      throw new Error('DB should not be reached when the local mock gate fails.');
    },
  };
  const req = {
    app: { locals: { config } },
    auth: { userId: 'customer-1', role: 'customer' },
    params: { id: '1' },
    body,
  };
  return { db, req };
}

test('local QRIS mock stays disabled unless explicitly enabled outside production', async () => {
  const disabled = {
    isProduction: false,
    runtime: { allowLocalPaymentMock: false },
    integrations: { midtransMaxAttempts: 3 },
  };
  await assert.rejects(
    () => startLocalMockPayment(context(disabled, { method: 'QRIS' })),
    { code: 'LOCAL_PAYMENT_MOCK_NOT_ENABLED', statusCode: 503 }
  );

  const production = {
    ...disabled,
    isProduction: true,
    runtime: { allowLocalPaymentMock: true },
  };
  await assert.rejects(
    () => startLocalMockPayment(context(production, { method: 'QRIS' })),
    { code: 'LOCAL_PAYMENT_MOCK_NOT_ENABLED', statusCode: 503 }
  );
});

test('local mock requires a configured attempt limit and a known result status', async () => {
  const noAttemptLimit = {
    isProduction: false,
    runtime: { allowLocalPaymentMock: true },
    integrations: { midtransMaxAttempts: null },
  };
  await assert.rejects(
    () => startLocalMockPayment(context(noAttemptLimit, { method: 'QRIS' })),
    { code: 'PAYMENT_RETRY_POLICY_NOT_CONFIGURED', statusCode: 503 }
  );

  const enabled = {
    isProduction: false,
    runtime: { allowLocalPaymentMock: true },
    integrations: { midtransMaxAttempts: 3 },
  };
  await assert.rejects(
    () => setLocalMockPaymentResult(context(enabled, { status: 'UNKNOWN' })),
    { code: 'PAYMENT_RESULT_INVALID', statusCode: 422 }
  );
});

test('checkout QRIS/E-Wallet/Tunai didukung di semua layanan saat mock aktif', () => {
  const enabled = {
    isProduction: false,
    runtime: { allowLocalPaymentMock: true, allowRideCheckout: true },
    integrations: {
      paymentProvider: 'midtrans',
      midtransMaxAttempts: 3,
      midtransServerKey: 'SB-Mid-server-test',
      midtransNotificationSecret: 'SB-Mid-secret-test',
    },
  };
  assert.equal(resolveCheckoutPaymentMethod(enabled, {}), 'QRIS');
  assert.equal(resolveCheckoutPaymentMethod(enabled, { paymentMethod: 'qris' }), 'QRIS');
  assert.equal(resolveCheckoutPaymentMethod(enabled, { paymentMethod: 'EWALLET' }), 'EWALLET');
  assert.equal(resolveCheckoutPaymentMethod(enabled, { paymentMethod: 'CASH' }), 'CASH');
  assert.equal(resolveCheckoutPaymentMethod(enabled, { paymentMethod: 'MIDTRANS' }), 'MIDTRANS');
  assert.throws(
    () => resolveCheckoutPaymentMethod(enabled, { paymentMethod: 'CARD' }),
    { code: 'PAYMENT_METHOD_NOT_SUPPORTED', statusCode: 422 }
  );

  const disabled = {
    ...enabled,
    runtime: { allowLocalPaymentMock: false, allowRideCheckout: true },
  };
  assert.equal(resolveCheckoutPaymentMethod(disabled, {}), 'MIDTRANS');
  assert.throws(
    () => resolveCheckoutPaymentMethod(disabled, { paymentMethod: 'QRIS' }),
    { code: 'PAYMENT_METHOD_NOT_SUPPORTED', statusCode: 422 }
  );
});
