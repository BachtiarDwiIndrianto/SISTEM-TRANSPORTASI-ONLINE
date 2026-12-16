import { Router } from 'express';
import { getMigrationPlanStatus } from '../../db/migrationPlan.js';

function buildIntegrationStatus(integrations) {
  const summary = integrations?.getStatusSummary?.() ?? {};
  const providers = Object.entries(summary).map(([name, descriptor]) => ({
    name,
    active: Boolean(descriptor?.active),
    isStub: Boolean(descriptor?.isStub),
  }));
  return {
    active: providers.filter((provider) => provider.active).length,
    total: providers.length,
    providers,
  };
}

function buildReadiness({ db, integrations }) {
  const databaseStatus = db?.getStatus?.() ?? { active: false, gates: [] };
  const integrationStatus = buildIntegrationStatus(integrations);
  const migrationStatus = getMigrationPlanStatus();
  const reasons = [];

  if (!databaseStatus.active) {
    reasons.push('DATABASE_INACTIVE');
  }
  if (integrationStatus.total > 0 && integrationStatus.active < integrationStatus.total) {
    reasons.push('INTEGRATIONS_INACTIVE');
  }
  if (migrationStatus.planErrors.length > 0) {
    reasons.push('MIGRATION_PLAN_INVALID');
  }

  const ready = reasons.length === 0;

  return {
    ready,
    reasons,
    database: {
      active: Boolean(databaseStatus.active),
      gates: databaseStatus.gates ?? [],
    },
    integrations: integrationStatus,
    migration: {
      toolConfigured: migrationStatus.migrationToolConfigured,
      executionAvailable: migrationStatus.migrationExecutionAllowed,
      pendingDecisions: migrationStatus.pendingDecisions,
      planErrors: migrationStatus.planErrors,
    },
  };
}

export function createHealthRouter({ config, integrations, db } = {}) {
  const router = Router();

  router.get('/health', (req, res) => {
    res.status(200).json({
      data: {
        status: 'ok',
        service: 'ojek-online-backend',
        environment: config?.nodeEnv ?? 'development',
        phase: 'phase-7b-foundation',
        uptimeSeconds: Math.floor(process.uptime()),
        timestamp: new Date().toISOString(),
      },
      meta: {
        requestId: req.requestId,
      },
    });
  });

  router.get('/ready', (req, res) => {
    const readiness = buildReadiness({ db, integrations });

    res.status(readiness.ready ? 200 : 503).json({
      data: {
        status: readiness.ready ? 'ready' : 'not_ready',
        service: 'ojek-online-backend',
        environment: config?.nodeEnv ?? 'development',
        phase: 'phase-7b-foundation',
        ready: readiness.ready,
        checks: {
          database: readiness.database,
          integrations: readiness.integrations,
          migration: readiness.migration,
        },
        reasons: readiness.reasons,
        timestamp: new Date().toISOString(),
      },
      meta: {
        requestId: req.requestId,
      },
    });
  });

  return router;
}
