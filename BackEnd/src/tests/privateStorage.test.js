import assert from 'node:assert/strict';
import { mkdtemp, rm } from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import { describe, it } from 'node:test';
import { createPrivateDocumentStorage } from '../integrations/storage/privateDocumentStorage.js';

describe('private delivery handover storage', () => {
  it('stores a valid private image under the delivery namespace and opens it by reference', async () => {
    const root = await mkdtemp(path.join(os.tmpdir(), 'delivery-proof-'));
    const storage = createPrivateDocumentStorage({ localStorageDir: root });
    const bytes = Buffer.from([0xff, 0xd8, 0xff, 0x00, 0x01]);
    try {
      const saved = await storage.savePrivateObject({
        bytes,
        mimeType: 'image/jpeg',
        namespace: 'delivery-handover',
      });
      assert.match(saved.storageRef, /^delivery-handover\/[0-9a-f-]{36}$/i);
      assert.equal(await storage.hasPrivateObject(saved.storageRef), true);
      const reopenedStorage = createPrivateDocumentStorage({ localStorageDir: root });
      assert.equal(await reopenedStorage.hasPrivateObject(saved.storageRef), true);
      const opened = await reopenedStorage.openPrivateStream(saved.storageRef);
      assert.equal(opened.mimeType, 'image/jpeg');
      assert.equal(opened.size, bytes.length);
      await new Promise((resolve, reject) => {
        const chunks = [];
        opened.stream.on('data', (chunk) => chunks.push(chunk));
        opened.stream.on('error', reject);
        opened.stream.on('end', () => {
          assert.deepEqual(Buffer.concat(chunks), bytes);
          resolve();
        });
      });
      await storage.deletePrivateObject(saved.storageRef);
      assert.equal(await storage.hasPrivateObject(saved.storageRef), false);
    } finally {
      await rm(root, { recursive: true, force: true });
    }
  });
});
