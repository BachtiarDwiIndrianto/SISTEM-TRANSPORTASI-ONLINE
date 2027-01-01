import { Router } from 'express';
import { CLIENT_TYPES, ROLES } from '../../config/constants.js';
import { requireClientType, requireRole, requireVerifiedDriver } from '../../middlewares/authorize.js';
import { createUnreleasedFeatureGate, createTbdFeatureHandler } from '../../middlewares/gatedFeature.js';
import { validateRequest } from '../../middlewares/validate.js';
import { createDbHandler } from '../../utils/routeHandler.js';
import {
  isPlainObject,
  validateNoForbiddenClientFields,
  validatePositiveIntParam,
} from '../../utils/validators.js';
import { cancelOrder } from '../../services/orderService.js';

export function createCancellationsRouter({ config, authenticate, db }) {
  const router = Router();
  const live = db?.isEnabled?.() === true;
  const handle = createDbHandler(db);
  const cancellationsReleased = Boolean(
    config?.runtime?.allowRideCheckout ||
    (config?.runtime?.allowFoodDeliveryCheckout && (
      (!config?.isProduction && config?.runtime?.allowLocalPaymentMock) ||
      config?.runtime?.allowCr001PilotActivation
    ))
  );
  const unreleasedFeature = cancellationsReleased
    ? (_req, _res, next) => next()
    : createUnreleasedFeatureGate({ gateIds: ['TD-13'], featureName: 'pembatalan pesanan' });

  router.post(
    '/orders/:id/cancellations',
    authenticate,
    requireClientType(CLIENT_TYPES.CUSTOMER_APP, CLIENT_TYPES.DRIVER_APP),
    requireRole(ROLES.CUSTOMER, ROLES.DRIVER),
    unreleasedFeature,
    (req, res, next) => {
      if (req.auth.role === ROLES.DRIVER) {
        requireVerifiedDriver()(req, res, next);
        return;
      }
      next();
    },
    validateRequest({
      params: validatePositiveIntParam('id'),
      body: (body) => {
        if (!isPlainObject(body)) {
          return { valid: false, errors: [{ field: 'body', message: 'Payload pembatalan tidak valid.' }] };
        }
        const errors = [
          ...validateNoForbiddenClientFields(body, [
            'cancellationFee',
            'cancellation_fee',
            'fee',
            'cancelledByRole',
          ]),
        ];
        if (body.action !== 'preview' && body.action !== 'confirm') {
          errors.push({ field: 'action', message: 'action harus preview atau confirm.' });
        }
        if (body.action === 'confirm' && (!Number.isInteger(body.version) || body.version < 1)) {
          errors.push({ field: 'version', message: 'version wajib berupa bilangan bulat >= 1 saat confirm.' });
        }
        if (body.action === 'confirm' && (typeof body.reason !== 'string' || body.reason.trim().length < 5 || body.reason.trim().length > 1000)) {
          errors.push({ field: 'reason', message: 'reason wajib 5 sampai 1000 karakter saat confirm.' });
        }
        return errors.length > 0 ? { valid: false, errors } : { valid: true, value: body };
      },
    }),
    live
      ? handle(cancelOrder)
      : createTbdFeatureHandler({ gateId: 'TD-13, TD-16', featureName: 'pembatalan pesanan' })
  );

  return router;
}
