import test from 'node:test';
import assert from 'node:assert/strict';

import { getProfileAward } from '../services/awardService.js';

const period = Object.freeze({
  from: '2026-01-01T00:00:00.000Z',
  to: '2026-01-31T00:00:00.000Z',
});

const notReady = async () => ({
  data: {
    ready: false,
    missingCriteria: ['rating'],
    period,
    method: 'SAW',
  },
});

test('lencana ditahan ketika SPK belum siap', async () => {
  const result = await getProfileAward({
    db: {},
    req: { auth: { role: 'driver', userId: 'driver-1' } },
    decisionProvider: notReady,
  });

  assert.equal(result.data.award, null);
  assert.equal(result.data.reason, 'SPK_NOT_READY');
  assert.deepEqual(result.data.missingCriteria, ['rating']);
  assert.equal(result.meta.gated, true);
});

test('lencana hanya diberikan kepada peringkat pertama', async () => {
  const result = await getProfileAward({
    db: {},
    req: { auth: { role: 'driver', userId: 'public-driver-1' } },
    decisionProvider: async () => ({
      data: {
        ready: true,
        missingCriteria: [],
        period,
        method: 'SAW',
        rankings: [
          { rank: 1, publicId: 'public-driver-1', score: 0.91 },
          { rank: 2, publicId: 'public-driver-2', score: 0.84 },
        ],
      },
    }),
  });

  assert.equal(result.data.reason, null);
  assert.equal(result.data.award.title, 'Driver Terbaik');
  assert.equal(result.data.award.rank, 1);
  assert.equal(result.data.award.score, 0.91);
  assert.equal(result.meta.gated, false);
});

test('peringkat dua tidak mendapat lencana', async () => {
  const result = await getProfileAward({
    db: {},
    req: { auth: { role: 'customer', userId: 'public-customer-2' } },
    decisionProvider: async () => ({
      data: {
        ready: true,
        missingCriteria: [],
        period,
        method: 'SAW',
        rankings: [
          { rank: 1, publicId: 'public-customer-1', score: 0.9 },
          { rank: 2, publicId: 'public-customer-2', score: 0.8 },
        ],
      },
    }),
  });

  assert.equal(result.data.award, null);
  assert.equal(result.data.reason, 'NOT_TOP_RANKED');
  assert.equal(result.meta.gated, false);
});

test('peran di luar Pelanggan dan Driver tidak mendapat lencana', async () => {
  const result = await getProfileAward({
    db: {},
    req: { auth: { role: 'admin', userId: 'public-admin-1' } },
    decisionProvider: notReady,
  });

  assert.equal(result.data.award, null);
  assert.equal(result.data.reason, 'ROLE_NOT_ELIGIBLE');
  assert.equal(result.meta.gated, true);
});
