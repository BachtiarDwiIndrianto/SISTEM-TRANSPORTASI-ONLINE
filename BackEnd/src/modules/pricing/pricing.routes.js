import { Router } from 'express';
import { CLIENT_TYPES, ROLES, SERVICE_CATALOG } from '../../config/constants.js';
import { AppError } from '../../middlewares/errorHandler.js';
import { requireClientType, requireRole } from '../../middlewares/authorize.js';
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
import { createEstimate, listServices } from '../../services/orderService.js';

export function createPricingRouter({ config, authenticate, db }) {
  const router = Router();
  const live = db?.isEnabled?.() === true;
  const handle = createDbHandler(db);
  const estimateLimiter = createRateLimiter({
    windowMs: config.rateLimit.windowMs,
    maxRequests: config.rateLimit.maxRequests,
  });

  // EP-PRC-001: Availability is derived from service-specific runtime and provider readiness.
  router.get(
    '/services',
    authenticate,
    requireRole(ROLES.CUSTOMER, ROLES.DRIVER),
    live
      ? handle(listServices)
      : (req, res) => {
          const items = SERVICE_CATALOG.map((service) => ({
            ...service,
            serviceId: service.serviceId,
            isAvailableForNewOrders: false,
            releasePhaseConfigured: false,
          }));

          res.status(200).json({
            data: items,
            meta: { requestId: req.requestId },
          });
        }
  );

  router.post(
    '/pricing/estimates',
    authenticate,
    requireClientType(CLIENT_TYPES.CUSTOMER_APP),
    requireRole(ROLES.CUSTOMER),
    estimateLimiter,
    validateRequest({
      body: (body) => {
        if (!isPlainObject(body)) {
          return { valid: false, errors: [{ field: 'body', message: 'Payload estimasi tidak valid.' }] };
        }
        const errors = [
          ...validateNoForbiddenClientFields(body, [
            'estimatedFare',
            'finalFare',
            'tarif',
            'fare',
            'price',
          ]),
        ];
        if (body.promoCode !== undefined && (typeof body.promoCode !== 'string' || !/^[A-Za-z0-9_-]{3,40}$/.test(body.promoCode.trim()))) errors.push({ field: 'promoCode', message: 'Kode Promo tidak valid.' });
        if (typeof body.serviceId !== 'string' || !/^[1-9]\d*$/.test(body.serviceId)) {
          errors.push({ field: 'serviceId', message: 'serviceId harus berupa integer positif.' });
        }
        errors.push(...validateCoordinatesPoint(body.pickup, 'pickup'));
        errors.push(...validateCoordinatesPoint(body.dropoff, 'dropoff'));
        return errors.length > 0 ? { valid: false, errors } : { valid: true, value: body };
      },
    }),
    (req, _res, next) => {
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
      ? handle(createEstimate)
      : createTbdFeatureHandler({ gateId: 'TD-11, TD-07', featureName: 'estimasi rute dan perkiraan biaya' })
  );

  return router;
}
