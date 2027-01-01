import { Router } from 'express';
import { CLIENT_TYPES, ROLES } from '../../config/constants.js';
import {
  requireClientType,
  requireRole,
  requireVerifiedDriver,
} from '../../middlewares/authorize.js';
import { createUnreleasedFeatureGate, createTbdFeatureHandler } from '../../middlewares/gatedFeature.js';
import { validateRequest } from '../../middlewares/validate.js';
import { isPlainObject, validatePositiveIntParam } from '../../utils/validators.js';
import { createDbHandler } from '../../utils/routeHandler.js';
import { acceptOffer, listOffers, rejectOffer } from '../../services/orderService.js';

export function createMatchingRouter({ config, authenticate, db }) {
  const router = Router();
  const live = db?.isEnabled?.() === true;
  const handle = createDbHandler(db);
  const matchingReleased = Boolean(
    config?.runtime?.allowRideCheckout ||
    (config?.runtime?.allowFoodDeliveryCheckout && (
      (!config?.isProduction && config?.runtime?.allowLocalPaymentMock) ||
      config?.runtime?.allowCr001PilotActivation
    ))
  );
  const unreleasedFeature = matchingReleased
    ? (_req, _res, next) => next()
    : createUnreleasedFeatureGate({ gateIds: ['TD-12'], featureName: 'pencarian dan pencocokan Driver' });
  const guardVerifiedDriver = [
    authenticate,
    requireClientType(CLIENT_TYPES.DRIVER_APP),
    requireRole(ROLES.DRIVER),
    requireVerifiedDriver(),
  ];

  router.get(
    '/drivers/me/offers',
    ...guardVerifiedDriver,
    unreleasedFeature,
    live
      ? handle(listOffers)
      : createTbdFeatureHandler({ gateId: 'TD-12, TD-16', featureName: 'daftar tawaran pesanan driver' })
  );

  router.post(
    '/orders/:id/accept',
    ...guardVerifiedDriver,
    unreleasedFeature,
    validateRequest({
      params: validatePositiveIntParam('id'),
      body: (body) => {
        if (!isPlainObject(body) || typeof body.offerId !== 'string' || !/^[1-9]\d*$/.test(body.offerId)) {
          return {
            valid: false,
            errors: [{ field: 'offerId', message: 'offerId wajib berupa integer positif.' }],
          };
        }
        return { valid: true, value: body };
      },
    }),
    live
      ? handle(acceptOffer)
      : createTbdFeatureHandler({ gateId: 'TD-12, TD-16', featureName: 'klaim atomik tawaran pesanan' })
  );

  router.post(
    '/orders/:id/reject',
    ...guardVerifiedDriver,
    unreleasedFeature,
    validateRequest({
      params: validatePositiveIntParam('id'),
      body: (body) => {
        if (!isPlainObject(body)) {
          return { valid: false, errors: [{ field: 'body', message: 'Payload penolakan tidak valid.' }] };
        }
        const errors = [];
        if (typeof body.offerId !== 'string' || !/^[1-9]\d*$/.test(body.offerId)) {
          errors.push({ field: 'offerId', message: 'offerId wajib berupa integer positif.' });
        }
        if (body.reason !== undefined && typeof body.reason !== 'string') {
          errors.push({ field: 'reason', message: 'reason harus berupa string.' });
        }
        return errors.length > 0 ? { valid: false, errors } : { valid: true, value: body };
      },
    }),
    live
      ? handle(rejectOffer)
      : createTbdFeatureHandler({ gateId: 'TD-12, TD-16', featureName: 'penolakan tawaran pesanan' })
  );

  return router;
}
