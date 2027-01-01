import { Router } from 'express';
import {
  CLIENT_TYPES,
  GATED_TRIP_EVENTS,
  ROLES,
  TRIP_EVENTS,
} from '../../config/constants.js';
import { AppError } from '../../middlewares/errorHandler.js';
import {
  requireClientType,
  requireRole,
  requireVerifiedDriver,
} from '../../middlewares/authorize.js';
import { createUnreleasedFeatureGate, createTbdFeatureHandler } from '../../middlewares/gatedFeature.js';
import { validateRequest } from '../../middlewares/validate.js';
import {
  isPlainObject,
  validateNoForbiddenClientFields,
  validatePositiveIntParam,
} from '../../utils/validators.js';
import { createDbHandler } from '../../utils/routeHandler.js';
import { recordTripEvent } from '../../services/orderService.js';

export function createTripsRouter({ config, authenticate, db }) {
  const router = Router();
  const live = db?.isEnabled?.() === true;
  const handle = createDbHandler(db);
  const transitionsReleased = Boolean(
    config?.runtime?.allowRideCheckout ||
    (config?.runtime?.allowFoodDeliveryCheckout && (
      (!config?.isProduction && config?.runtime?.allowLocalPaymentMock) ||
      config?.runtime?.allowCr001PilotActivation
    ))
  );
  const unreleasedFeature = transitionsReleased
    ? (_req, _res, next) => next()
    : createUnreleasedFeatureGate({ gateIds: ['TD-13'], featureName: 'transisi status perjalanan' });

  router.post(
    '/orders/:id/events',
    authenticate,
    requireClientType(CLIENT_TYPES.DRIVER_APP),
    requireRole(ROLES.DRIVER),
    requireVerifiedDriver(),
    unreleasedFeature,
    validateRequest({
      params: validatePositiveIntParam('id'),
      body: (body) => {
        if (!isPlainObject(body)) {
          return { valid: false, errors: [{ field: 'body', message: 'Payload event perjalanan tidak valid.' }] };
        }
        const errors = [
          ...validateNoForbiddenClientFields(body, [
            'status',
            'status_pesanan',
            'tarif',
            'finalFare',
            'paymentStatus',
          ]),
        ];
        if (typeof body.event !== 'string' || (!TRIP_EVENTS.includes(body.event) && !GATED_TRIP_EVENTS.includes(body.event))) {
          errors.push({
            field: 'event',
            message: 'event perjalanan tidak dikenal.',
          });
        }
        if (!Number.isInteger(body.version) || body.version < 1) {
          errors.push({
            field: 'version',
            message: 'version wajib berupa bilangan bulat >= 1.',
          });
        }
        return errors.length > 0 ? { valid: false, errors } : { valid: true, value: body };
      },
    }),
    (req, _res, next) => {
      if (GATED_TRIP_EVENTS.includes(req.body.event)) {
        next(
          new AppError(
            501,
            'FEATURE_GATED_TBD',
            `Event ${req.body.event} belum diaktifkan dan menunggu keputusan TD-13.`,
            [{ gateId: 'TD-13', event: req.body.event, active: false }]
          )
        );
        return;
      }
      next();
    },
    live
      ? handle(recordTripEvent)
      : createTbdFeatureHandler({ gateId: 'TD-13, TD-11, TD-16', featureName: 'transisi status perjalanan' })
  );

  return router;
}
