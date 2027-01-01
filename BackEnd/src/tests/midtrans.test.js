import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { describe, it } from 'node:test';
import { createMidtransCheckout, isMidtransConfigured, verifyMidtransNotification } from '../integrations/payments/midtrans.js';

const config = {
  integrations: {
    paymentProvider: 'midtrans',
    midtransEnvironment: 'sandbox',
    midtransServerKey: 'sandbox-server-key',
    midtransNotificationSecret: 'notification-secret',
  },
};

function makeNotification(overrides = {}) {
  const notification = {
    order_id: 'ORD-TEST-1',
    status_code: '200',
    gross_amount: '18000.00',
    transaction_status: 'settlement',
    fraud_status: 'accept',
    ...overrides,
  };
  notification.signature_key = createHash('sha512')
    .update(`${notification.order_id}${notification.status_code}${notification.gross_amount}notification-secret`)
    .digest('hex');
  return notification;
}

describe('Midtrans checkout notifications', () => {
  it('requires both server and notification secrets', () => {
    assert.equal(isMidtransConfigured(config), true);
    assert.equal(isMidtransConfigured({ integrations: { ...config.integrations, midtransNotificationSecret: '' } }), false);
  });

  it('accepts a signed settlement and returns the amount for server comparison', () => {
    assert.deepEqual(verifyMidtransNotification({ config, notification: makeNotification() }), {
      orderId: 'ORD-TEST-1',
      status: 'PAID',
      amount: 18000,
      paymentType: null,
    });
  });

  it('sends the configured HTTPS notification URL with Snap checkout requests', async () => {
    const originalFetch = globalThis.fetch;
    let requestHeaders;
    globalThis.fetch = async (_url, options) => {
      requestHeaders = options.headers;
      return {
        ok: true,
        json: async () => ({ token: 'snap-token', redirect_url: 'https://app.sandbox.midtrans.com/snap/test' }),
      };
    };
    try {
      await createMidtransCheckout({
        config: {
          integrations: {
            ...config.integrations,
            midtransNotificationUrl: 'https://tunnel.example/api/v1/payments/midtrans/notification',
          },
        },
        orderId: 'ORD-TEST-URL',
        amount: 10000,
      });
      assert.equal(
        requestHeaders['X-Override-Notification'],
        'https://tunnel.example/api/v1/payments/midtrans/notification',
      );
    } finally {
      globalThis.fetch = originalFetch;
    }
  });

  it('rejects altered signatures and unapproved capture states', () => {
    const altered = makeNotification();
    altered.gross_amount = '1.00';
    assert.equal(verifyMidtransNotification({ config, notification: altered }), null);
    assert.equal(verifyMidtransNotification({ config, notification: makeNotification({ transaction_status: 'capture', status_code: '201' }) }), null);
  });

  it('maps pending, denied, canceled, expired, and refunded states', () => {
    for (const [transaction_status, expected] of [
      ['pending', 'PENDING'],
      ['deny', 'DENIED'],
      ['expire', 'EXPIRED'],
      ['cancel', 'CANCELLED'],
      ['refund', 'REFUNDED'],
    ]) {
      assert.equal(
        verifyMidtransNotification({ config, notification: makeNotification({ transaction_status }) })?.status,
        expected,
      );
    }
  });
});
