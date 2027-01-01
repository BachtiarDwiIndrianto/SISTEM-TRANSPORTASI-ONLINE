import assert from 'node:assert/strict';
import { describe, it } from 'node:test';
import { cancelOrder, recordTripEvent } from '../services/orderService.js';

function makeDriverDb({ order, customerId = 10 }) {
  const queries = [];
  const statements = [];
  const db = {
    queries,
    statements,
    query: async (sql) => {
      queries.push(sql);
      const normalized = sql.replace(/\s+/gu, ' ');
      if (normalized.includes('SELECT id, verification_status, availability_status FROM drivers WHERE id')) {
        return [[{ id: 20, verification_status: 'APPROVED', availability_status: 'ONLINE' }], []];
      }
      if (normalized.includes('SELECT id FROM users WHERE public_id')) return [[{ id: customerId }], []];
      if (normalized.includes('SELECT id, customer_id, driver_id, service_code, status, version FROM orders')) return [[order], []];
      throw new Error(`Unexpected database query: ${sql}`);
    },
    withTransaction: (callback) => callback({
      execute: async (sql) => {
        statements.push(sql);
        const normalized = sql.replace(/\s+/gu, ' ');
        if (normalized.includes('FROM orders') && normalized.includes('FOR UPDATE')) return [[order], []];
        if (normalized.includes('SELECT user_id FROM drivers')) return [[{ user_id: 10 }], []];
        return [[], []];
      },
    }),
  };
  return db;
}

const driverAuth = { userId: 'driver-public-id', role: 'driver', driverId: '20' };
const rideConfig = {
  runtime: { allowRideCheckout: true },
  integrations: { mapProvider: 'osrm', mapRoutingBaseUrl: 'http://localhost:5000' },
};

describe('Driver arrival and cancellation actions', () => {
  it('records arrival, advances the version, and notifies the customer in the transaction', async () => {
    const order = { id: 55, customer_id: 10, driver_id: 20, service_code: 'OJEK', status: 'DRIVER_EN_ROUTE', version: 4 };
    const db = makeDriverDb({ order });
    const result = await recordTripEvent({
      db,
      req: { params: { id: '55' }, auth: driverAuth, app: { locals: { config: rideConfig } }, body: { event: 'DRIVER_ARRIVED', version: 4 } },
    });

    assert.deepEqual(result.data, { orderId: '55', status: 'DRIVER_ARRIVED', version: 5 });
    assert.ok(db.statements.some((sql) => sql.includes("UPDATE orders SET status = $1, version = version + 1")));
    assert.ok(db.statements.some((sql) => sql.includes("INSERT INTO order_status_history")));
    assert.ok(db.statements.some((sql) => sql.includes("INSERT INTO notifications") && sql.includes('DRIVER_ARRIVED')));
    assert.equal(db.queries.some((sql) => sql.includes('INSERT INTO notifications')), false);
  });

  it('cancels a pre-trip order with a reason and notifies the customer in the transaction', async () => {
    const order = { id: 55, customer_id: 10, driver_id: 20, service_code: 'OJEK', status: 'DRIVER_ARRIVED', version: 6 };
    const db = makeDriverDb({ order });
    const result = await cancelOrder({
      db,
      req: {
        params: { id: '55' },
        auth: driverAuth,
        app: { locals: { config: rideConfig } },
        body: { action: 'confirm', reason: 'Penjemputan tidak dapat dilanjutkan.', version: 6 },
      },
    });

    assert.match(db.queries.find((sql) => sql.includes('FROM orders WHERE id')), /service_code/u);
    assert.deepEqual(result.data, {
      orderId: '55',
      status: 'CANCELLED',
      version: 7,
      cancellationFee: null,
      feeStatus: 'NOT_CHARGED_PENDING_POLICY',
    });
    assert.ok(db.statements.some((sql) => sql.includes("UPDATE orders SET status = 'CANCELLED'")));
    assert.ok(db.statements.some((sql) => sql.includes('UPDATE payments')));
    assert.ok(db.statements.some((sql) => sql.includes("INSERT INTO notifications") && sql.includes('ORDER_CANCELLED')));
  });

  it('does not allow Driver cancellation after the trip starts', async () => {
    const db = makeDriverDb({
      order: { id: 55, customer_id: 10, driver_id: 20, service_code: 'OJEK', status: 'IN_TRIP', version: 7 },
    });

    await assert.rejects(
      cancelOrder({
        db,
        req: {
          params: { id: '55' },
          auth: driverAuth,
          app: { locals: { config: rideConfig } },
          body: { action: 'confirm', reason: 'Alasan pembatalan.', version: 7 },
        },
      }),
      (error) => error.code === 'ORDER_NOT_CANCELLABLE'
    );
    assert.equal(db.statements.length, 0);
  });
});
