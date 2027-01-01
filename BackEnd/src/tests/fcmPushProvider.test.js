import assert from 'node:assert/strict';
import { generateKeyPairSync } from 'node:crypto';
import { describe, it } from 'node:test';
import { createFcmPushProvider } from '../integrations/notifications/fcmPushProvider.js';

describe('Firebase Cloud Messaging provider', () => {
  it('authorizes with service-account JWT and sends an HTTP v1 message', async () => {
    const { privateKey } = generateKeyPairSync('rsa', { modulusLength: 2048 });
    const requests = [];
    const provider = createFcmPushProvider({
      projectId: 'test-project',
      serviceAccountJson: JSON.stringify({ client_email: 'push@test.invalid', private_key: privateKey.export({ type: 'pkcs8', format: 'pem' }).toString() }),
      fetchImpl: async (url, options) => {
        requests.push({ url, options });
        return requests.length === 1
          ? { ok: true, json: async () => ({ access_token: 'access-token', expires_in: 3600 }) }
          : { ok: true, json: async () => ({ name: 'projects/test-project/messages/123' }) };
      },
    });
    const result = await provider.sendPush({ token: 'device-token', title: 'Order status', body: 'Delivered', data: { orderId: 42 } });
    assert.equal(result.sent, true);
    assert.equal(requests.length, 2);
    assert.match(requests[1].url, /projects\/test-project\/messages:send$/);
    assert.equal(JSON.parse(requests[1].options.body).message.data.orderId, '42');
  });

  it('rejects incomplete service-account configuration', () => {
    assert.throws(() => createFcmPushProvider({ projectId: '', serviceAccountJson: '{}' }), (error) => error.code === 'FCM_NOT_CONFIGURED');
  });
});
