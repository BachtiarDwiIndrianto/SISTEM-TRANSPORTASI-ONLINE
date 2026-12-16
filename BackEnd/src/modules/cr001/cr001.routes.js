import { Router } from 'express';
import { CLIENT_TYPES, ROLES } from '../../config/constants.js';
import {
  requireClientType,
  requireIdempotencyKey,
  requireManagerReadOnly,
  requirePermission,
  requireRole,
} from '../../middlewares/authorize.js';
import { createCr001BlockedHandler } from '../../middlewares/gatedFeature.js';
import { validateRequest } from '../../middlewares/validate.js';
import {
  validatePaginationAndSort,
  validatePositiveIntParam,
} from '../../utils/validators.js';

export function createCr001Router({ authenticate }) {
  const router = Router();
  const guardCustomer = [
    authenticate,
    requireClientType(CLIENT_TYPES.CUSTOMER_APP),
    requireRole(ROLES.CUSTOMER),
  ];
  const guardAdmin = [
    authenticate,
    requireClientType(CLIENT_TYPES.ADMIN_WEB),
    requireRole(ROLES.ADMIN),
  ];

  // EP-CAT-001 & EP-CAT-002: Food catalog (gated CR001-TBD-01, CR001-TBD-10).
  router.get(
    '/catalog/food/merchants',
    ...guardCustomer,
    validateRequest({ query: validatePaginationAndSort() }),
    createCr001BlockedHandler({
      gateIds: ['CR001-TBD-01', 'CR001-TBD-10'],
      featureName: 'katalog merchant Makanan',
    })
  );

  router.get(
    '/catalog/food/merchants/:merchantId/menu',
    ...guardCustomer,
    validateRequest({
      params: validatePositiveIntParam('merchantId'),
      query: validatePaginationAndSort(),
    }),
    createCr001BlockedHandler({
      gateIds: ['CR001-TBD-01', 'CR001-TBD-02', 'CR001-TBD-10'],
      featureName: 'menu merchant Makanan',
    })
  );

  // EP-FOD-001 & EP-FOD-002: Food orders (gated CR001-TBD-01/02/08/10/11).
  router.post(
    '/orders/food',
    ...guardCustomer,
    requireIdempotencyKey(),
    createCr001BlockedHandler({
      gateIds: ['CR001-TBD-01', 'CR001-TBD-02', 'CR001-TBD-08', 'CR001-TBD-10'],
      featureName: 'pemesanan Makanan',
    })
  );

  router.get(
    '/orders/:orderId/food-details',
    authenticate,
    requireRole(ROLES.CUSTOMER, ROLES.DRIVER, ROLES.ADMIN),
    (req, res, next) => {
      if (req.auth.role === ROLES.ADMIN) {
        requirePermission('admin.orders.read')(req, res, next);
        return;
      }
      next();
    },
    validateRequest({ params: validatePositiveIntParam('orderId') }),
    createCr001BlockedHandler({
      gateIds: ['CR001-TBD-10', 'CR001-TBD-11'],
      featureName: 'detail pesanan Makanan',
    })
  );

  // EP-DEL-001 & EP-DEL-002: Delivery orders (gated CR001-TBD-02/03/04/08/10/11).
  router.post(
    '/orders/deliveries',
    ...guardCustomer,
    requireIdempotencyKey(),
    createCr001BlockedHandler({
      gateIds: ['CR001-TBD-02', 'CR001-TBD-03', 'CR001-TBD-04', 'CR001-TBD-08', 'CR001-TBD-10'],
      featureName: 'pemesanan Kirim',
    })
  );

  router.get(
    '/orders/:orderId/shipment-details',
    authenticate,
    requireRole(ROLES.CUSTOMER, ROLES.DRIVER, ROLES.ADMIN),
    (req, res, next) => {
      if (req.auth.role === ROLES.ADMIN) {
        requirePermission('admin.orders.read')(req, res, next);
        return;
      }
      next();
    },
    validateRequest({ params: validatePositiveIntParam('orderId') }),
    createCr001BlockedHandler({
      gateIds: ['CR001-TBD-03', 'CR001-TBD-10', 'CR001-TBD-11'],
      featureName: 'detail pengiriman Kirim',
    })
  );

  // EP-PRO-001 & EP-PRO-002: Customer Promos (gated CR001-TBD-07/08/10).
  router.get(
    '/promos',
    ...guardCustomer,
    validateRequest({ query: validatePaginationAndSort({ allowServiceCode: true }) }),
    createCr001BlockedHandler({
      gateIds: ['CR001-TBD-07', 'CR001-TBD-10'],
      featureName: 'daftar Promo',
    })
  );

  router.post(
    '/promos/validate',
    ...guardCustomer,
    createCr001BlockedHandler({
      gateIds: ['CR001-TBD-07', 'CR001-TBD-08'],
      featureName: 'validasi Promo',
    })
  );

  // EP-ADM-PRO-001..003: Admin Promos (default-deny TD-29 + CR001-TBD-07/10).
  router.get(
    '/admin/promos',
    ...guardAdmin,
    requirePermission('promo.read'),
    validateRequest({ query: validatePaginationAndSort({ allowServiceCode: true }) }),
    createCr001BlockedHandler({
      gateIds: ['CR001-TBD-07', 'CR001-TBD-10'],
      featureName: 'daftar Promo admin',
    })
  );

  router.post(
    '/admin/promos',
    ...guardAdmin,
    requirePermission('promo.write'),
    createCr001BlockedHandler({
      gateIds: ['CR001-TBD-07', 'CR001-TBD-10'],
      featureName: 'pembuatan Promo admin',
    })
  );

  router.get(
    '/admin/promos/:promoId',
    ...guardAdmin,
    requirePermission('promo.read'),
    validateRequest({ params: validatePositiveIntParam('promoId') }),
    createCr001BlockedHandler({
      gateIds: ['CR001-TBD-07', 'CR001-TBD-10'],
      featureName: 'detail Promo admin',
    })
  );

  router.patch(
    '/admin/promos/:promoId',
    ...guardAdmin,
    requirePermission('promo.write'),
    validateRequest({ params: validatePositiveIntParam('promoId') }),
    createCr001BlockedHandler({
      gateIds: ['CR001-TBD-07', 'CR001-TBD-10'],
      featureName: 'pembaruan Promo admin',
    })
  );

  // EP-MGR-PRO-001: Manager Promo report (Read-Only + gated CR001-TBD-07/10).
  router.use(
    '/manager/reports/promotions',
    authenticate,
    requireClientType(CLIENT_TYPES.MANAGER_WEB),
    requireRole(ROLES.MANAGER),
    requireManagerReadOnly()
  );

  router.get(
    '/manager/reports/promotions',
    validateRequest({
      query: validatePaginationAndSort({ requireDateRange: true, allowServiceCode: true }),
    }),
    createCr001BlockedHandler({
      gateIds: ['CR001-TBD-07', 'CR001-TBD-10'],
      featureName: 'laporan penggunaan Promo manajer',
    })
  );

  return router;
}
