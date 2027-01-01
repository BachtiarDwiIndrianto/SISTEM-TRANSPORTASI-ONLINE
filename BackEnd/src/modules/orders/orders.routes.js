import { Router } from 'express';
import { CLIENT_TYPES, LOCAL_MOCK_PAYMENT_METHODS, PAYMENT_METHODS, ROLES } from '../../config/constants.js';
import { AppError } from '../../middlewares/errorHandler.js';
import {
  requireClientType,
  requireIdempotencyKey,
  requireRole,
} from '../../middlewares/authorize.js';
import { createTbdFeatureHandler } from '../../middlewares/gatedFeature.js';
import { createRateLimiter } from '../../middlewares/rateLimiter.js';
import { validateRequest } from '../../middlewares/validate.js';
import {
  areSameCoordinates,
  isPlainObject,
  validateCoordinatesPoint,
  validateNoForbiddenClientFields,
} from '../../utils/validators.js';
import { createDbHandler } from '../../utils/routeHandler.js';
import { createOrder } from '../../services/orderService.js';
import { isMidtransRuntimeReady } from '../../integrations/payments/midtrans.js';

export function createOrdersRouter({ config, authenticate, db }) {
  const router = Router();
  const live = db?.isEnabled?.() === true;
  const handle = createDbHandler(db);
  const orderLimiter = createRateLimiter({
    windowMs: config.rateLimit.windowMs,
    maxRequests: config.rateLimit.maxRequests,
  });
  router.post(
    '/orders',
    authenticate,
    requireClientType(CLIENT_TYPES.CUSTOMER_APP),
    requireRole(ROLES.CUSTOMER),
    requireIdempotencyKey(),
    orderLimiter,
    validateRequest({
      body: (body) => {
        if (!isPlainObject(body)) {
          return { valid: false, errors: [{ field: 'body', message: 'Payload pesanan tidak valid.' }] };
        }
        const errors = [
          ...validateNoForbiddenClientFields(body, [
            'customerId',
            'estimatedFare',
            'finalFare',
            'tarif',
            'fare',
            'price',
            'status',
            'status_pesanan',
            'promoCode',
            'promoId',
          ]),
        ];
        if (typeof body.serviceId !== 'string' || !/^[1-9]\d*$/.test(body.serviceId)) {
          errors.push({ field: 'serviceId', message: 'serviceId harus berupa integer positif.' });
        }
        if (typeof body.estimateRef !== 'string' || !body.estimateRef.trim()) {
          errors.push({ field: 'estimateRef', message: 'estimateRef wajib diisi.' });
        }
        errors.push(...validateCoordinatesPoint(body.pickup, 'pickup'));
        errors.push(...validateCoordinatesPoint(body.dropoff, 'dropoff'));
        return errors.length > 0 ? { valid: false, errors } : { valid: true, value: body };
      },
    }),
    (req, _res, next) => {
      const allowedMethods = [PAYMENT_METHODS.CASH];
      if (!config?.isProduction && config?.runtime?.allowLocalPaymentMock) {
        allowedMethods.push(...LOCAL_MOCK_PAYMENT_METHODS);
      }
      if (config?.runtime?.allowRideCheckout && isMidtransRuntimeReady(config)) {
        allowedMethods.push(PAYMENT_METHODS.MIDTRANS);
      }
      if (!allowedMethods.includes(req.body.paymentMethod)) {
        next(
          new AppError(
            422,
            'PAYMENT_METHOD_NOT_SUPPORTED',
            'Metode pembayaran belum didukung (TD-34).',
            [{ gateId: 'TD-34', supportedMethods: allowedMethods }]
          )
        );
        return;
      }
      if (areSameCoordinates(req.body.pickup, req.body.dropoff)) {
        next(
          new AppError(
            422,
            'SAME_PICKUP_AND_DROPOFF',
            'Titik jemput dan tujuan tidak boleh sama.'
          )
        );
        return;
      }
      next();
    },
    live
      ? handle(createOrder)
      : createTbdFeatureHandler({ gateId: 'TD-11, TD-12, TD-16', featureName: 'pembuatan pesanan transportasi' })
  );

  return router;
}
