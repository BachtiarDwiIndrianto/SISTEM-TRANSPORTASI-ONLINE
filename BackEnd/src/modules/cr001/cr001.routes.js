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
import { createRateLimiter } from '../../middlewares/rateLimiter.js';
import { validateRequest } from '../../middlewares/validate.js';
import { createDbHandler } from '../../utils/routeHandler.js';
import { listFoodMerchantMenu, listFoodMerchants } from '../../services/cr001CatalogService.js';
import {
  createCheckoutEstimate,
  createDeliveryOrder,
  createFoodOrder,
  getDeliveryOrderDetails,
  getFoodOrderDetails,
  saveDeliveryHandoverPhoto,
  openDeliveryHandoverPhoto,
} from '../../services/checkoutService.js';
import { validateCheckoutEstimate, validateCheckoutOrder } from './checkoutValidation.js';
import { listCustomerPromos, validatePromoEstimate } from '../../services/promoService.js';
import {
  validatePaginationAndSort,
  isPlainObject,
  validatePositiveIntParam,
} from '../../utils/validators.js';

export function createCr001Router({ authenticate, db, storage }) {
  const router = Router();
  const live = db?.isEnabled?.() === true;
  const handle = createDbHandler(db);
  const checkoutLimiter = createRateLimiter({ windowMs: 60_000, maxRequests: 20 });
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

  router.post(
    '/pricing/checkout-estimates',
    ...guardCustomer,
    checkoutLimiter,
    ...(live
      ? [validateRequest({ body: validateCheckoutEstimate }), handle(createCheckoutEstimate)]
      : [createCr001BlockedHandler({ gateIds: ['TD-07', 'TD-11', 'TD-16'], featureName: 'estimasi checkout Makanan/Kirim' })])
  );

  // Catalog browsing is safe once Admin has activated a merchant and priced menu items.
  router.get(
    '/catalog/food/merchants',
    ...guardCustomer,
    validateRequest({ query: validatePaginationAndSort() }),
    live ? handle(listFoodMerchants) : createCr001BlockedHandler({
      gateIds: ['CR001-TBD-01', 'CR001-TBD-10'],
      featureName: 'katalog merchant Makanan',
    })
  );

  router.post(
    '/orders/:orderId/shipment-proof',
    authenticate,
    requireClientType(CLIENT_TYPES.DRIVER_APP),
    requireRole(ROLES.DRIVER),
    validateRequest({ params: validatePositiveIntParam('orderId'), body: (body) => {
      if (!isPlainObject(body) || typeof body.fileBase64 !== 'string' || body.fileBase64.length > 7_000_000 || !['image/jpeg', 'image/png'].includes(body.mimeType)) {
        return { valid: false, errors: [{ field: 'photo', message: 'Kirim foto JPG atau PNG maksimal 5 MB.' }] };
      }
      return { valid: true, value: body };
    } }),
    live ? async (req, res, next) => {
      try {
        const result = await saveDeliveryHandoverPhoto({ db, req, storage });
        res.status(200).json({ ...result, meta: { requestId: req.requestId } });
      } catch (error) { next(error); }
    } : createCr001BlockedHandler({ gateIds: ['CR001-TBD-04', 'CR001-TBD-10'], featureName: 'foto bukti serah-terima Kirim' })
  );

  router.get(
    '/orders/:orderId/shipment-proof',
    authenticate,
    requireRole(ROLES.CUSTOMER, ROLES.DRIVER, ROLES.ADMIN),
    (req, res, next) => req.auth.role === ROLES.ADMIN
      ? requirePermission('admin.orders.read')(req, res, next)
      : next(),
    validateRequest({ params: validatePositiveIntParam('orderId') }),
    live ? async (req, res, next) => {
      try {
        const file = await openDeliveryHandoverPhoto({ db, req, storage });
        res.set({ 'Content-Type': file.mimeType, 'Content-Length': String(file.size), 'Cache-Control': 'private, no-store', 'X-Content-Type-Options': 'nosniff', 'Content-Disposition': 'inline' });
        file.stream.on('error', next).pipe(res);
      } catch (error) { next(error); }
    } : createCr001BlockedHandler({ gateIds: ['CR001-TBD-04', 'CR001-TBD-10'], featureName: 'foto bukti serah-terima Kirim' })
  );

  router.get(
    '/catalog/food/merchants/:merchantId/menu',
    ...guardCustomer,
    validateRequest({
      params: validatePositiveIntParam('merchantId'),
      query: validatePaginationAndSort(),
    }),
    live ? handle(listFoodMerchantMenu) : createCr001BlockedHandler({
      gateIds: ['CR001-TBD-01', 'CR001-TBD-02', 'CR001-TBD-10'],
      featureName: 'menu merchant Makanan',
    })
  );

  // EP-FOD-001 & EP-FOD-002: Food orders (gated CR001-TBD-01/02/08/10/11).
  router.post(
    '/orders/food',
    ...guardCustomer,
    requireIdempotencyKey(),
    checkoutLimiter,
    ...(live
      ? [validateRequest({ body: validateCheckoutOrder }), handle(createFoodOrder)]
      : [createCr001BlockedHandler({ gateIds: ['CR001-TBD-01', 'CR001-TBD-02', 'CR001-TBD-08', 'CR001-TBD-10'], featureName: 'pemesanan Makanan' })])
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
    live
      ? handle(getFoodOrderDetails)
      : createCr001BlockedHandler({ gateIds: ['CR001-TBD-10', 'CR001-TBD-11'], featureName: 'detail pesanan Makanan' })
  );

  // EP-DEL-001 & EP-DEL-002: Delivery orders (gated CR001-TBD-02/03/04/08/10/11).
  router.post(
    '/orders/deliveries',
    ...guardCustomer,
    requireIdempotencyKey(),
    checkoutLimiter,
    ...(live
      ? [validateRequest({ body: validateCheckoutOrder }), handle(createDeliveryOrder)]
      : [createCr001BlockedHandler({ gateIds: ['CR001-TBD-02', 'CR001-TBD-03', 'CR001-TBD-04', 'CR001-TBD-08', 'CR001-TBD-10'], featureName: 'pemesanan Kirim' })])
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
    live
      ? handle(getDeliveryOrderDetails)
      : createCr001BlockedHandler({ gateIds: ['CR001-TBD-03', 'CR001-TBD-10', 'CR001-TBD-11'], featureName: 'detail pengiriman Kirim' })
  );

  // Promo browsing is available independently; validation requires a signed server estimate.
  router.get(
    '/promos',
    ...guardCustomer,
    validateRequest({ query: validatePaginationAndSort({ allowServiceCode: true }) }),
    live ? handle(listCustomerPromos) : createCr001BlockedHandler({ gateIds: ['CR001-TBD-07', 'CR001-TBD-10'], featureName: 'daftar Promo' })
  );

  router.post(
    '/promos/validate',
    ...guardCustomer,
    checkoutLimiter,
    validateRequest({ body: (body) => {
      if (!isPlainObject(body)) return { valid: false, errors: [{ field: 'body', message: 'Payload validasi Promo tidak valid.' }] };
      const errors = [];
      if (typeof body.promoCode !== 'string' || !/^[A-Za-z0-9_-]{3,40}$/.test(body.promoCode.trim())) errors.push({ field: 'promoCode', message: 'Kode Promo tidak valid.' });
      if (typeof body.estimateRef !== 'string' || body.estimateRef.length < 20 || body.estimateRef.length > 16_384) errors.push({ field: 'estimateRef', message: 'estimateRef tidak valid.' });
      return errors.length ? { valid: false, errors } : { valid: true, value: body };
    } }),
    live ? handle(validatePromoEstimate) : createCr001BlockedHandler({ gateIds: ['CR001-TBD-07', 'CR001-TBD-08'], featureName: 'validasi Promo' })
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
