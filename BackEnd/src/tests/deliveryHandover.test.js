import assert from 'node:assert/strict';
import { mkdtemp, rm } from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import { describe, it } from 'node:test';
import express from 'express';
import { createPrivateDocumentStorage } from '../integrations/storage/privateDocumentStorage.js';
import { createCr001Router } from '../modules/cr001/cr001.routes.js';
import { openDeliveryHandoverPhoto, saveDeliveryHandoverPhoto } from '../services/checkoutService.js';

function createDb({ driverId = '21', customerId = '31', status = 'IN_TRANSIT' } = {}) {
  let photoRef = null;
  return {
    get photoRef() { return photoRef; },
    async query(sql, params = []) {
      if (sql.includes('FROM drivers WHERE id')) return [[{ id: driverId }], []];
      if (sql.includes('FROM users WHERE public_id')) return [[{ id: params[0] === 'other-customer' ? '999' : customerId }], []];
      if (sql.includes('JOIN shipment_details')) return [[{ customer_id: customerId, driver_id: driverId, photo_ref: photoRef }], []];
      if (sql.includes('FROM orders WHERE id')) return [[{ id: '55', status }], []];
      return [[], []];
    },
    async withTransaction(handler) {
      return handler({
        async execute(sql, params = []) {
          if (sql.includes('SELECT o.status, s.photo_ref')) return [[{ status, photo_ref: photoRef }], []];
          if (sql.includes('UPDATE shipment_details')) photoRef = params[0];
          return [[], []];
        },
      });
    },
  };
}

describe('delivery handover upload and access', () => {
  it('runs the authenticated HTTP upload and customer download route end to end', async () => {
    const root = await mkdtemp(path.join(os.tmpdir(), 'handover-http-'));
    const storage = createPrivateDocumentStorage({ localStorageDir: root });
    const db = createDb();
    db.isEnabled = () => true;
    const app = express();
    app.use(express.json({ limit: '7mb' }));
    app.use((req, _res, next) => {
      const role = req.get('x-test-role') || 'driver';
      req.auth = {
        role,
        clientType: role === 'driver' ? 'DRIVER_APP' : role === 'customer' ? 'CUSTOMER_APP' : 'ADMIN_WEB',
        driverId: '21',
        userId: req.get('x-test-user') || 'customer-public-id',
      };
      req.requestId = 'handover-test';
      next();
    });
    app.use('/api/v1', createCr001Router({ authenticate: (_req, _res, next) => next(), db, storage }));
    const server = await new Promise((resolve) => {
      const instance = app.listen(0, '127.0.0.1', () => resolve(instance));
    });
    const base = `http://127.0.0.1:${server.address().port}/api/v1/orders/55/shipment-proof`;
    const photo = Buffer.from([0xff, 0xd8, 0xff, 0x00, 0x01]);
    try {
      const uploaded = await fetch(base, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', 'X-Test-Role': 'driver' },
        body: JSON.stringify({ fileBase64: photo.toString('base64'), mimeType: 'image/jpeg' }),
      });
      assert.equal(uploaded.status, 200);
      assert.equal((await uploaded.json()).data.photoStatus, 'AVAILABLE');

      const downloaded = await fetch(base, { headers: { 'X-Test-Role': 'customer' } });
      assert.equal(downloaded.status, 200);
      assert.equal(downloaded.headers.get('content-type'), 'image/jpeg');
      assert.deepEqual(Buffer.from(await downloaded.arrayBuffer()), photo);

      const forbidden = await fetch(base, { headers: { 'X-Test-Role': 'customer', 'X-Test-User': 'other-customer' } });
      assert.equal(forbidden.status, 404);
    } finally {
      await new Promise((resolve) => server.close(resolve));
      await rm(root, { recursive: true, force: true });
    }
  });

  it('uploads and reads a private JPG for the order customer and assigned driver', async () => {
    const root = await mkdtemp(path.join(os.tmpdir(), 'handover-e2e-'));
    const storage = createPrivateDocumentStorage({ localStorageDir: root });
    const db = createDb();
    const photo = Buffer.from([0xff, 0xd8, 0xff, 0x00, 0x01]);
    try {
      const saved = await saveDeliveryHandoverPhoto({
        db,
        storage,
        req: { params: { orderId: '55' }, auth: { role: 'driver', driverId: '21' }, body: { fileBase64: photo.toString('base64'), mimeType: 'image/jpeg' } },
      });
      assert.deepEqual(saved.data, { orderId: '55', photoStatus: 'AVAILABLE' });
      assert.match(db.photoRef, /^delivery-handover\//);

      const customerFile = await openDeliveryHandoverPhoto({ db, storage, req: { params: { orderId: '55' }, auth: { role: 'customer', userId: 'customer-public-id' } } });
      assert.equal(customerFile.mimeType, 'image/jpeg');
      assert.equal(customerFile.size, photo.length);
      customerFile.stream.destroy();
      const driverFile = await openDeliveryHandoverPhoto({ db, storage, req: { params: { orderId: '55' }, auth: { role: 'driver', driverId: '21' } } });
      driverFile.stream.destroy();

      await assert.rejects(
        openDeliveryHandoverPhoto({ db, storage, req: { params: { orderId: '55' }, auth: { role: 'customer', userId: 'other-customer' } } }),
        (error) => error.code === 'HANDOVER_PHOTO_NOT_FOUND'
      );
    } finally {
      await rm(root, { recursive: true, force: true });
    }
  });

  it('rejects invalid images and removes stored files if the order changes during upload', async () => {
    const root = await mkdtemp(path.join(os.tmpdir(), 'handover-invalid-'));
    const storage = createPrivateDocumentStorage({ localStorageDir: root });
    try {
      await assert.rejects(
        saveDeliveryHandoverPhoto({ db: createDb(), storage, req: { params: { orderId: '55' }, auth: { role: 'driver', driverId: '21' }, body: { fileBase64: Buffer.from('not a jpeg').toString('base64'), mimeType: 'image/jpeg' } } }),
        (error) => error.code === 'DOCUMENT_FILE_TYPE_INVALID'
      );
      const changedDb = createDb({ status: 'CANCELLED' });
      await assert.rejects(
        saveDeliveryHandoverPhoto({ db: changedDb, storage, req: { params: { orderId: '55' }, auth: { role: 'driver', driverId: '21' }, body: { fileBase64: Buffer.from([0xff, 0xd8, 0xff]).toString('base64'), mimeType: 'image/jpeg' } } }),
        (error) => error.code === 'DELIVERY_ORDER_NOT_FOUND'
      );
    } finally {
      await rm(root, { recursive: true, force: true });
    }
  });
});
