import assert from 'node:assert/strict';
import { describe, it } from 'node:test';
import { eligibleDriverFare, finalizeDriverEarning } from '../services/earningsService.js';

describe('TD-15 coursework commission settlement', () => {
  it('uses gross fare before Promo for Ojek and Mobil', () => {
    assert.equal(eligibleDriverFare('OJEK', { totalFare: 10_000, payableTotal: 8_000, promoDiscount: 2_000 }), 10_000);
    assert.equal(eligibleDriverFare('MOBIL', { grossTotal: 25_000, totalFare: 20_000, discount: 5_000 }), 25_000);
  });

  it('uses delivery fare only for Food and Delivery', () => {
    assert.equal(eligibleDriverFare('FOOD', { subtotal: 80_000, deliveryFare: 12_500 }), 12_500);
    assert.equal(eligibleDriverFare('DELIVERY', { totalFare: 15_000, deliveryFare: 15_000 }), 15_000);
  });

  it('settles exact shares only after completion and full payment', async () => {
    const calls = [];
    const connection = {
      execute: async (sql, values) => {
        calls.push({ sql, values });
        if (sql.startsWith('SELECT')) return [[{
          service_code: 'OJEK',
          order_status: 'COMPLETED',
          fare_snapshot: { totalFare: 10_001, payableTotal: 8_001, promoDiscount: 2_000 },
          payment_status: 'PAID',
          payment_amount: 8_001,
        }]];
        return [[{ order_id: values[1] }]];
      },
    };

    assert.equal(await finalizeDriverEarning(connection, '44'), true);
    assert.equal(calls[1].values[0], 8_501);
    assert.equal(calls[1].values[1], '44');
    assert.match(calls[1].sql, /status = 'CONFIRMED'/);
  });

  it('does not settle an unpaid order', async () => {
    let updates = 0;
    const connection = {
      execute: async (sql) => {
        if (sql.startsWith('SELECT')) return [[{
          service_code: 'FOOD',
          order_status: 'DELIVERED',
          fare_snapshot: { deliveryFare: 12_000, totalFare: 90_000 },
          payment_status: 'PENDING',
          payment_amount: 90_000,
        }]];
        updates++;
        return [[]];
      },
    };
    assert.equal(await finalizeDriverEarning(connection, '45'), false);
    assert.equal(updates, 0);
  });
});
