import assert from 'node:assert/strict';
import test from 'node:test';

import { getOrderRating, submitOrderRating } from '../services/ratingService.js';

const completedOrder = Object.freeze({
  id: 41,
  customer_id: 7,
  driver_id: 12,
  driver_user_id: 8,
  status: 'COMPLETED',
  updated_at: '2026-12-22T08:00:00.000Z',
  completed_at: new Date(Date.now() - 60_000).toISOString(),
});

function database({ order = completedOrder, existingRating = null, actorId = 7 } = {}) {
  const calls = [];
  const connection = {
    async execute(sql, params) {
      calls.push({ sql, params });
      if (sql.includes('FROM orders o')) return [[order].filter(Boolean)];
      if (sql.includes('SELECT id FROM users')) return [[{ id: actorId }]];
      if (sql.includes('FROM order_ratings')) return [[existingRating].filter(Boolean)];
      if (sql.includes('INSERT INTO order_ratings')) {
        return [[{ rating: params[3], created_at: new Date(), updated_at: new Date() }]];
      }
      throw new Error(`Unexpected query: ${sql}`);
    },
  };
  return {
    calls,
    db: { withTransaction: (callback) => callback(connection) },
  };
}

test('GET returns the signed-in customer rating and the 24-hour edit window', async () => {
  const { db } = database({ existingRating: { rating: 4, created_at: new Date(), updated_at: new Date() } });
  const result = await getOrderRating({
    db,
    req: { params: { orderId: '41' }, auth: { userId: 'customer-public-id', role: 'customer' } },
  });

  assert.equal(result.data.rating, 4);
  assert.equal(result.data.ratingRole, 'customer');
  assert.equal(result.data.canEdit, true);
  assert.equal(Date.parse(result.data.editableUntil), Date.parse(completedOrder.completed_at) + 86_400_000);
});

test('customer submission writes a real rating for the assigned driver', async () => {
  const { db, calls } = database();
  const result = await submitOrderRating({
    db,
    req: { params: { orderId: '41' }, auth: { userId: 'customer-public-id', role: 'customer' }, body: { rating: 5 } },
  });

  assert.equal(result.data.rating, 5);
  const insert = calls.find(({ sql }) => sql.includes('INSERT INTO order_ratings'));
  assert.deepEqual(insert.params, [41, 7, 8, 5]);
});

test('driver submission writes a real rating for the ordering customer', async () => {
  const { db, calls } = database({ actorId: 8 });
  const result = await submitOrderRating({
    db,
    req: { params: { orderId: '41' }, auth: { userId: 'driver-public-id', role: 'driver' }, body: { rating: 3 } },
  });

  assert.equal(result.data.ratingRole, 'driver');
  const insert = calls.find(({ sql }) => sql.includes('INSERT INTO order_ratings'));
  assert.deepEqual(insert.params, [41, 8, 7, 3]);
});

test('rejects ratings from users who are not participants in the order', async () => {
  const { db } = database();
  await assert.rejects(
    () => submitOrderRating({
      db,
      req: { params: { orderId: '41' }, auth: { userId: 'customer-public-id', role: 'driver' }, body: { rating: 5 } },
    }),
    { code: 'ORDER_NOT_FOUND', statusCode: 404 },
  );
});

test('rejects ratings for orders that are not completed', async () => {
  const { db } = database({ order: { ...completedOrder, status: 'IN_TRIP' } });
  await assert.rejects(
    () => submitOrderRating({
      db,
      req: { params: { orderId: '41' }, auth: { userId: 'customer-public-id', role: 'customer' }, body: { rating: 5 } },
    }),
    { code: 'ORDER_NOT_COMPLETED', statusCode: 409 },
  );
});

test('rejects new submissions after the 24-hour rating window', async () => {
  const { db } = database({ order: { ...completedOrder, completed_at: '2026-01-01T00:00:00.000Z' } });
  await assert.rejects(
    () => submitOrderRating({
      db,
      req: { params: { orderId: '41' }, auth: { userId: 'customer-public-id', role: 'customer' }, body: { rating: 5 } },
    }),
    { code: 'RATING_WINDOW_CLOSED', statusCode: 409 },
  );
});
