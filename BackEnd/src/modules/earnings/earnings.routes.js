import { Router } from 'express';
import { CLIENT_TYPES, ROLES } from '../../config/constants.js';
import { requireClientType, requireRole } from '../../middlewares/authorize.js';
import { createTbdFeatureHandler } from '../../middlewares/gatedFeature.js';
import { validateRequest } from '../../middlewares/validate.js';
import { validatePaginationAndSort } from '../../utils/validators.js';
import { createDbHandler } from '../../utils/routeHandler.js';
import { listEarnings } from '../../services/orderService.js';

export function createEarningsRouter({ authenticate, db }) {
  const router = Router();
  const live = db?.isEnabled?.() === true;
  const handle = createDbHandler(db);

  router.get(
    '/drivers/me/earnings',
    authenticate,
    requireClientType(CLIENT_TYPES.DRIVER_APP),
    requireRole(ROLES.DRIVER),
    validateRequest({
      query: validatePaginationAndSort(),
    }),
    live
      ? handle(listEarnings)
      : createTbdFeatureHandler({
          gateId: 'TD-16, TD-17',
          featureName: 'riwayat pendapatan dan komisi driver',
        })
  );

  return router;
}
