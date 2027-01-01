import express from 'express';
import { loadEnv } from './config/env.js';
import { createDatabaseClient } from './db/databaseClient.js';
import { createAuthenticateMiddleware } from './middlewares/authenticate.js';
import { requestIdMiddleware } from './middlewares/requestId.js';
import { createRequestLogger } from './middlewares/requestLogger.js';
import { createSecurityMiddleware } from './middlewares/security.js';
import { errorHandler, notFoundHandler } from './middlewares/errorHandler.js';
import { createIntegrationRegistry } from './integrations/index.js';
import { createHealthRouter } from './modules/health/health.routes.js';
import { createAuthRouter } from './modules/auth/auth.routes.js';
import { createCustomersRouter } from './modules/customers/customers.routes.js';
import { createDriversRouter } from './modules/drivers/drivers.routes.js';
import { createVehiclesRouter } from './modules/vehicles/vehicles.routes.js';
import { createLocationsRouter } from './modules/locations/locations.routes.js';
import { createPricingRouter } from './modules/pricing/pricing.routes.js';
import { createPlacesRouter } from './modules/places/places.routes.js';
import { createOrdersRouter } from './modules/orders/orders.routes.js';
import { createMatchingRouter } from './modules/matching/matching.routes.js';
import { createTripsRouter } from './modules/trips/trips.routes.js';
import { createCancellationsRouter } from './modules/cancellations/cancellations.routes.js';
import { createPaymentsRouter } from './modules/payments/payments.routes.js';
import { createEarningsRouter } from './modules/earnings/earnings.routes.js';
import { createHistoryRouter } from './modules/history/history.routes.js';
import { createNotificationsRouter } from './modules/notifications/notifications.routes.js';
import { createSupportRouter } from './modules/support/support.routes.js';
import { createAdminRouter } from './modules/admin/admin.routes.js';
import { createManagerRouter } from './modules/manager/manager.routes.js';
import { createCr001Router } from './modules/cr001/cr001.routes.js';
import { createAwardsRouter } from './modules/awards/awards.routes.js';
import { isSessionRevoked } from './services/authService.js';
import { createPushDeliveryWorker } from './services/pushDeliveryWorker.js';

export function createApp(customConfig, options = {}) {
  const config = customConfig ?? loadEnv();
  const app = express();
  const integrations = createIntegrationRegistry(config);
  const db = createDatabaseClient(config);
  const authenticate = createAuthenticateMiddleware({
    config,
    isSessionRevoked:
      options.isSessionRevoked ??
      (async (sessionId) => isSessionRevoked({ db, sessionId })),
  });

  app.locals.config = config;
  app.locals.integrations = integrations;
  app.locals.db = db;
  if (db?.isEnabled?.() && config.integrations.pushProvider === 'fcm') {
    const pushWorker = createPushDeliveryWorker({
      db,
      provider: integrations.notifications,
      encryptionKey: config.integrations.pushTokenEncryptionKey,
    });
    const timer = setInterval(() => pushWorker.runOnce().catch((error) => {
      console.error(JSON.stringify({ event: 'push_worker_failed', errorName: error?.name ?? 'Error' }));
    }), 5_000);
    timer.unref?.();
  }

  app.disable('x-powered-by');
  app.use(requestIdMiddleware);
  app.use(createRequestLogger({ enabled: !config.isTest }));
  app.use(...createSecurityMiddleware(config.corsAllowedOrigins));
  app.use(express.json({ limit: '7mb' }));

  const healthRouter = createHealthRouter({ config, integrations, db });
  app.use('/', healthRouter);
  app.use(config.apiPrefix, healthRouter);

  const apiRouters = [
    createAuthRouter({ config, authenticate, db, otpProvider: integrations.otp }),
    createCustomersRouter({ authenticate, db }),
    createDriversRouter({ authenticate, db, storage: integrations.storage }),
    createVehiclesRouter({ authenticate, db }),
    createLocationsRouter({ authenticate, db }),
    createPricingRouter({ config, authenticate, db }),
    createPlacesRouter({ config, authenticate }),
    createOrdersRouter({ config, authenticate, db }),
    createMatchingRouter({ config, authenticate, db }),
    createTripsRouter({ config, authenticate, db }),
    createCancellationsRouter({ config, authenticate, db }),
    createPaymentsRouter({ config, authenticate, db }),
    createEarningsRouter({ authenticate, db }),
    createHistoryRouter({ authenticate, db }),
    createNotificationsRouter({ authenticate, db }),
    createSupportRouter({ authenticate, db }),
    createAdminRouter({ authenticate, db, storage: integrations.storage }),
    createCr001Router({ authenticate, db, storage: integrations.storage }),
    createManagerRouter({ authenticate, db }),
    createAwardsRouter({ authenticate, db }),
  ];

  for (const router of apiRouters) {
    app.use(config.apiPrefix, router);
  }

  app.use(notFoundHandler);
  app.use(errorHandler);

  return app;
}
