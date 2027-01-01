import assert from 'node:assert/strict';
import test from 'node:test';

import { getAdminDecisionSupport } from '../services/adminService.js';

const period = { from: '2026-12-01T00:00:00.000Z', to: '2026-12-23T00:00:00.000Z' };

function request(role, rows, config = {}) {
  return getAdminDecisionSupport({
    db: { query: async () => [rows] },
    req: { app: { locals: { config } }, validated: { query: { role, ...period } } },
  });
}

test('driver SPK reads the stored average rating and becomes ready', async () => {
  const result = await request('driver', [{
    id: 12,
    public_id: 'driver-public-12',
    name: 'Driver 12',
    assigned_orders: '4',
    completed_orders: '3',
    driver_cancellations: '0',
    pickup_samples: '3',
    on_time_pickups: '2',
    average_rating: '4.50',
    rating_count: '2',
  }]);

  assert.equal(result.data.ready, true);
  assert.equal(result.data.alternatives[0].values.rating, 4.5);
  assert.equal(result.data.alternatives[0].sample.ratingCount, 2);
  assert.equal(result.data.rankings[0].rank, 1);
});

test('customer SPK reads the stored average rating and becomes ready', async () => {
  const result = await request('customer', [{
    id: 7,
    public_id: 'customer-public-7',
    name: 'Customer 7',
    order_frequency: '3',
    completed_orders: '2',
    customer_cancellations: '0',
    paid_amount: '145000',
    average_rating: '5.00',
    rating_count: '2',
  }]);

  assert.equal(result.data.ready, true);
  assert.equal(result.data.alternatives[0].values.rating, 5);
  assert.equal(result.data.alternatives[0].sample.ratingCount, 2);
  assert.equal(result.data.rankings[0].rank, 1);
});

test('local SPK uses a clearly labeled stable rating when a candidate has no recorded rating', async () => {
  const result = await request('driver', [{
    id: 12,
    public_id: 'driver-public-12',
    name: 'Driver 12',
    assigned_orders: '2',
    completed_orders: '1',
    driver_cancellations: '0',
    pickup_samples: '0',
    on_time_pickups: '0',
    average_rating: null,
    rating_count: '0',
  }], { isProduction: false, runtime: { allowLocalPaymentMock: true } });

  assert.equal(result.data.ready, true);
  assert.deepEqual(result.data.missingCriteria, []);
  assert.equal(result.data.simulatedRatingCount, 1);
  assert.equal(result.data.alternatives[0].sample.ratingSource, 'simulation');
  assert.ok(result.data.alternatives[0].values.rating >= 3);
  assert.ok(result.data.alternatives[0].values.rating <= 5);
  assert.equal(result.data.rankings[0].rank, 1);
});
