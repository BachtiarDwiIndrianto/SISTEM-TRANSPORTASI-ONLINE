import { Router } from 'express';
import { ROLES } from '../../config/constants.js';
import { requireRole, requireVerifiedDriver } from '../../middlewares/authorize.js';
import { createTbdFeatureHandler } from '../../middlewares/gatedFeature.js';
import { validateRequest } from '../../middlewares/validate.js';
import {
  isPlainObject,
  validateNoForbiddenClientFields,
  validatePositiveIntParam,
} from '../../utils/validators.js';

export function createCancellationsRouter({ authenticate }) {
  const router = Router();

  router.post(
    '/orders/:id/cancellations',
    authenticate,
    requireRole(ROLES.CUSTOMER, ROLES.DRIVER),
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
        return errors.length > 0 ? { valid: false, errors } : { valid: true, value: body };
      },
    }),
    createTbdFeatureHandler({ gateId: 'TD-13, TD-16', featureName: 'pembatalan pesanan' })
  );

  return router;
}
