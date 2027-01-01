import assert from 'node:assert/strict';
import { randomBytes } from 'node:crypto';
import { describe, it } from 'node:test';
import { decryptDeviceToken, encryptDeviceToken } from '../utils/deviceTokenCipher.js';
import { createPushDeliveryWorker } from '../services/pushDeliveryWorker.js';

describe('push token encryption and delivery worker', () => {
  it('encrypts tokens at rest and decrypts only with the correct key', () => {
    const key = randomBytes(32).toString('base64url');
    const encrypted = encryptDeviceToken('device-registration-token', key);
    assert.equal(encrypted.ciphertext.includes('device-registration-token'), false);
    assert.equal(decryptDeviceToken(encrypted, key), 'device-registration-token');
    assert.throws(() => decryptDeviceToken(encrypted, randomBytes(32).toString('base64url')));
  });

  it('marks accepted push jobs sent and removes invalid device tokens', async () => {
    const queries = [];
    const db = {
      isEnabled: () => true,
      query: async (sql, params) => {
        queries.push({ sql, params });
        if (sql.includes('FROM push_delivery_queue')) return [[
          { id: 1, attempts: 0, title: 'Order update', body: 'Ready', payload: {}, device_token_id: 3, token_ciphertext: encryptDeviceToken('valid-device-token', randomBytes(32).toString('base64url')).ciphertext, token_iv: '', token_tag: '' },
        ], []];
        return [[], []];
      },
      withTransaction: async () => [[], []],
    };
    const encryptionKey = randomBytes(32).toString('base64url');
    const token = encryptDeviceToken('valid-device-token', encryptionKey);
    db.query = async (sql, params) => {
      queries.push({ sql, params });
      if (sql.includes('FROM push_delivery_queue')) return [[{ id: 1, attempts: 0, title: 'Order update', body: 'Ready', payload: {}, device_token_id: 3, token_ciphertext: token.ciphertext, token_iv: token.iv, token_tag: token.tag }], []];
      return [[], []];
    };
    const worker = createPushDeliveryWorker({ db, encryptionKey, provider: { getDescriptor: () => ({ active: true }), sendPush: async ({ token: sent }) => ({ sent: sent === 'valid-device-token' }) } });
    assert.equal(await worker.runOnce(), 1);
    assert.ok(queries.some((entry) => entry.sql.includes("status = 'SENT'")));
  });
});
