import { getAdminDecisionSupport } from './adminService.js';

const AWARD_TITLES = Object.freeze({
  driver: 'Driver Terbaik',
  customer: 'Pelanggan Terbaik',
});

function asPublicId(value) {
  const id = String(value ?? '').trim();
  return id || null;
}

export async function getProfileAward({
  db,
  req,
  decisionProvider = getAdminDecisionSupport,
}) {
  const role = req.auth?.role;
  if (!Object.hasOwn(AWARD_TITLES, role)) {
    return {
      data: { award: null, reason: 'ROLE_NOT_ELIGIBLE' },
      meta: { gated: true },
    };
  }

  const to = new Date().toISOString();
  const from = new Date(Date.now() - 30 * 24 * 60 * 60 * 1000).toISOString();
  const decision = await decisionProvider({
    db,
    req: { validated: { query: { role, from, to } } },
  });
  const result = decision.data;

  if (!result.ready) {
    return {
      data: {
        award: null,
        reason: 'SPK_NOT_READY',
        missingCriteria: result.missingCriteria,
        period: result.period,
      },
      meta: { gated: true, method: result.method },
    };
  }

  const subjectPublicId = asPublicId(req.auth?.userId ?? req.auth?.sub);
  const top = result.rankings.find((item) => item.rank === 1);
  if (!top || asPublicId(top.publicId) !== subjectPublicId) {
    return {
      data: { award: null, reason: 'NOT_TOP_RANKED', period: result.period },
      meta: { gated: false, method: result.method },
    };
  }

  return {
    data: {
      award: {
        title: AWARD_TITLES[role],
        role,
        rank: top.rank,
        score: top.score,
        period: result.period,
        method: result.method,
      },
      reason: null,
    },
    meta: { gated: false, method: result.method },
  };
}
