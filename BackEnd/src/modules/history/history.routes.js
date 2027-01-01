import { Router } from 'express';
import { ORDER_STATUSES, ROLES } from '../../config/constants.js';
import { requirePermission, requireRole } from '../../middlewares/authorize.js';
import { createTbdFeatureHandler } from '../../middlewares/gatedFeature.js';
import { validateRequest } from '../../middlewares/validate.js';
import {
  validatePaginationAndSort,
  validatePositiveIntParam,
} from '../../utils/validators.js';
import { createDbHandler } from '../../utils/routeHandler.js';
import { getOrderDetail, listOrders } from '../../services/orderService.js';

export function createHistoryRouter({ authenticate, db }) {
  const router = Router();
  const live = db?.isEnabled?.() === true;
  const handle = createDbHandler(db);

  router.get(
    '/orders',
    authenticate,
    requireRole(ROLES.CUSTOMER, ROLES.DRIVER),
    validateRequest({
      query: (query = {}) => {
        const base = validatePaginationAndSort({
          allowedStatuses: ORDER_STATUSES,
          allowServiceCode: true,
        })(query);
        if (!base.valid) return base;
        if (query.search !== undefined && (typeof query.search !== 'string' || query.search.trim().length < 1 || query.search.trim().length > 50)) {
          return { valid: false, errors: [{ field: 'search', message: 'search harus berisi 1 sampai 50 karakter.' }] };
        }
        if (query.statusGroup !== undefined && !['active', 'completed', 'cancelled', 'unsuccessful'].includes(query.statusGroup)) {
          return { valid: false, errors: [{ field: 'statusGroup', message: 'Filter kelompok status tidak valid.' }] };
        }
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
        return { ...base, value: { ...base.value, ...(query.search !== undefined ? { search: query.search.trim() } : {}) } };
      },
    }),
    live
      ? handle(listOrders)
      : createTbdFeatureHandler({ gateId: 'TD-16, TD-17', featureName: 'riwayat pesanan dan transaksi' })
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
    live
      ? handle(getOrderDetail)
      : createTbdFeatureHandler({ gateId: 'TD-16, TD-17', featureName: 'detail pesanan dan riwayat status' })
  );

  return router;
}
