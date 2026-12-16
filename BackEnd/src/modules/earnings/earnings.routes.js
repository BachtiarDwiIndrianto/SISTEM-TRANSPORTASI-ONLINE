import { Router } from 'express';
import { CLIENT_TYPES, ROLES } from '../../config/constants.js';
import { requireClientType, requireRole } from '../../middlewares/authorize.js';
import { createTbdFeatureHandler } from '../../middlewares/gatedFeature.js';
import { validateRequest } from '../../middlewares/validate.js';
import { validatePaginationAndSort } from '../../utils/validators.js';

export function createEarningsRouter({ authenticate }) {
  const router = Router();

  router.get(
    '/drivers/me/earnings',
    authenticate,
    requireClientType(CLIENT_TYPES.DRIVER_APP),
    requireRole(ROLES.DRIVER),
    validateRequest({
      query: validatePaginationAndSort(),
    }),
    createTbdFeatureHandler({
      gateId: 'TD-15, TD-16',
      featureName: 'riwayat pendapatan dan komisi driver',
    })
  );

  return router;
}
