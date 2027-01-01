import assert from 'node:assert/strict';
import { describe, it } from 'node:test';
import { getTracking, updateLocation } from '../services/customerDriverService.js';

describe('order-scoped live GPS tracking', () => {
  it('stores a driver position against the active order', async () => {
    const calls = [];
    const db = { query: async (sql, params) => {
      calls.push({ sql, params });
      if (sql.includes('FROM drivers')) return [[{ id: 17, availability_status: 'ONLINE' }], []];
      if (sql.includes('FROM orders')) return [[{ id: 81 }], []];
      return [[], []];
    } };
    const result = await updateLocation({ db, req: {
      auth: { role: 'driver', userId: 'driver-public-id', driverId: '17' },
      body: { orderId: '81', lat: -6.2, lng: 106.8, accuracy: 7, heading: 90, recordedAt: '2026-12-21T10:00:00.000Z' },
    } });

    assert.equal(result.data.recorded, true);
    const insert = calls.find(({ sql }) => sql.includes('INSERT INTO driver_locations'));
    assert.equal(insert.params[1], '81');
  });

  it('returns only the live point attached to the requested order without inventing a route ETA', async () => {
    const calls = [];
    const db = { query: async (sql, params) => {
      calls.push({ sql, params });
      if (sql.includes('FROM orders')) return [[{ id: 81, customer_id: 9, driver_id: 17, pickup_lat: -6.21, pickup_lng: 106.81, dropoff_lat: -6.3, dropoff_lng: 106.9, status: 'DRIVER_EN_ROUTE' }], []];
      if (sql.includes('FROM users')) return [[{ id: 9 }], []];
      if (sql.includes('FROM driver_locations')) return [[{ latitude: '-6.22', longitude: '106.82', accuracy: '6', heading: '91', recorded_at: new Date() }], []];
      throw new Error(`Unexpected query: ${sql}`);
    } };
    const result = await getTracking({ db, req: {
      params: { id: '81' },
      auth: { role: 'customer', userId: 'customer-public-id' },
      app: { locals: { config: { integrations: { mapProvider: 'stub', mapRoutingBaseUrl: '' }, runtime: {} } } },
    } });

    const pointQuery = calls.find(({ sql }) => sql.includes('FROM driver_locations'));
    assert.deepEqual(pointQuery.params, [17, 81]);
    assert.equal(result.data.latitude, '-6.22');
    assert.equal(result.data.route, null);
  });
});
