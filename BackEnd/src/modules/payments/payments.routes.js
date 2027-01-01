import { Router } from 'express';
import { CLIENT_TYPES, ROLES } from '../../config/constants.js';
import {
  requireClientType,
  requirePermission,
  requireRole,
  requireVerifiedDriver,
} from '../../middlewares/authorize.js';
import { createUnreleasedFeatureGate, createTbdFeatureHandler } from '../../middlewares/gatedFeature.js';
import { createRateLimiter } from '../../middlewares/rateLimiter.js';
import { validateRequest } from '../../middlewares/validate.js';
import { validatePositiveIntParam } from '../../utils/validators.js';
import { createDbHandler } from '../../utils/routeHandler.js';
import { confirmCashPayment, getPayment } from '../../services/orderService.js';
import {
  chooseCashFallback,
  handleMidtransNotification,
  setLocalMockPaymentResult,
  startLocalMockPayment,
  startMidtransPayment,
} from '../../services/checkoutService.js';

export function createPaymentsRouter({ config, authenticate, db }) {
  const router = Router();
  const live = db?.isEnabled?.() === true;
  const handle = createDbHandler(db);
  const cashConfirmationReleased = Boolean(
    config?.runtime?.allowRideCheckout ||
    (config?.runtime?.allowFoodDeliveryCheckout && (
      (!config?.isProduction && config?.runtime?.allowLocalPaymentMock) ||
      config?.runtime?.allowCr001PilotActivation
    ))
  );
  const unreleasedCashConfirmation = cashConfirmationReleased
    ? (_req, _res, next) => next()
    : createUnreleasedFeatureGate({ gateIds: ['TD-14'], featureName: 'konfirmasi pembayaran Tunai' });
  const paymentActionLimiter = createRateLimiter({ windowMs: 60_000, maxRequests: 8 });
  const guardCustomer = [
    authenticate,
    requireClientType(CLIENT_TYPES.CUSTOMER_APP),
    requireRole(ROLES.CUSTOMER),
  ];

  router.post(
    '/payments/midtrans/notification',
    live
      ? handle(handleMidtransNotification)
      : createTbdFeatureHandler({ gateId: 'TD-16, TD-17, TD-34', featureName: 'notifikasi pembayaran Midtrans' })
  );
  const guardDriver = [
    authenticate,
    requireClientType(CLIENT_TYPES.DRIVER_APP),
    requireRole(ROLES.DRIVER),
    requireVerifiedDriver(),
  ];

  router.get(
    '/orders/:id/payment',
    authenticate,
    requireRole(ROLES.CUSTOMER, ROLES.DRIVER, ROLES.ADMIN),
    (req, res, next) => {
      if (req.auth.role === ROLES.ADMIN) {
        requirePermission('admin.payments.read')(req, res, next);
        return;
      }
      next();
    },
    validateRequest({
      params: validatePositiveIntParam('id'),
    }),
    live
      ? handle(getPayment)
      : createTbdFeatureHandler({ gateId: 'TD-16, TD-17', featureName: 'status dan rincian pembayaran' })
  );

  router.post(
    '/orders/:id/payment/midtrans',
    ...guardCustomer,
    paymentActionLimiter,
    validateRequest({ params: validatePositiveIntParam('id') }),
    live
      ? handle(startMidtransPayment)
      : createTbdFeatureHandler({ gateId: 'TD-16, TD-17, TD-34', featureName: 'pembuatan pembayaran QRIS/E-Wallet' })
  );

  router.post(
    '/orders/:id/payment/local',
    ...guardCustomer,
    paymentActionLimiter,
    validateRequest({ params: validatePositiveIntParam('id') }),
    live
      ? handle(startLocalMockPayment)
      : createTbdFeatureHandler({ gateId: 'TD-16, TD-17, TD-34', featureName: 'pembayaran QRIS/E-Wallet mock lokal' })
  );

  router.post(
    '/orders/:id/payment/local/result',
    ...guardCustomer,
    paymentActionLimiter,
    validateRequest({ params: validatePositiveIntParam('id') }),
    live
      ? handle(setLocalMockPaymentResult)
      : createTbdFeatureHandler({ gateId: 'TD-16, TD-17, TD-34', featureName: 'hasil pembayaran mock lokal' })
  );

  router.post(
    '/orders/:id/payment/cash-fallback',
    ...guardCustomer,
    paymentActionLimiter,
    validateRequest({ params: validatePositiveIntParam('id') }),
    live
      ? handle(chooseCashFallback)
      : createTbdFeatureHandler({ gateId: 'TD-14, TD-16, TD-34', featureName: 'fallback Tunai setelah pembayaran digital' })
  );

  // Cash can be recorded after completion only when the server has an amount.
  router.post(
    '/orders/:id/payment/cash-confirm',
    ...guardDriver,
    unreleasedCashConfirmation,
    validateRequest({
      params: validatePositiveIntParam('id'),
    }),
    live
      ? handle(confirmCashPayment)
      : createTbdFeatureHandler({
          gateId: 'TD-14, TD-16',
          featureName: 'konfirmasi pembayaran tunai',
        })
  );

  return router;
}
