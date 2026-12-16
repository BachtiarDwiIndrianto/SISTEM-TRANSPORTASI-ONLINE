import { Router } from 'express';
import { ORDER_STATUSES, ROLES } from '../../config/constants.js';
import { requirePermission, requireRole } from '../../middlewares/authorize.js';
import { createTbdFeatureHandler } from '../../middlewares/gatedFeature.js';
import { validateRequest } from '../../middlewares/validate.js';
import {
  validatePaginationAndSort,
  validatePositiveIntParam,
} from '../../utils/validators.js';

export function createHistoryRouter({ authenticate }) {
  const router = Router();

  router.get(
    '/orders',
    authenticate,
    requireRole(ROLES.CUSTOMER, ROLES.DRIVER),
    validateRequest({
      query: (query = {}) => {
        const base = validatePaginationAndSort({
          allowedStatuses: ORDER_STATUSES,
        })(query);
        if (!base.valid) return base;
        if (
          query.view !== undefined &&
          query.view !== 'orders' &&
          query.view !== 'transactions'
        ) {
          return {
            valid: false,
            errors: [{ field: 'view', message: 'view harus orders atau transactions.' }],
          };
        }
        return base;
      },
    }),
    createTbdFeatureHandler({ gateId: 'TD-16, TD-17', featureName: 'riwayat pesanan dan transaksi' })
  );

  router.get(
    '/orders/:id',
    authenticate,
    requireRole(ROLES.CUSTOMER, ROLES.DRIVER, ROLES.ADMIN),
    (req, res, next) => {
      if (req.auth.role === ROLES.ADMIN) {
        requirePermission('admin.orders.read')(req, res, next);
        return;
      }
      next();
    },
    validateRequest({
      params: validatePositiveIntParam('id'),
    }),
    createTbdFeatureHandler({ gateId: 'TD-16, TD-17', featureName: 'detail pesanan dan riwayat status' })
  );

  return router;
}
