import { Router } from 'express';
import { CLIENT_TYPES, ROLES } from '../../config/constants.js';
import { requireClientType, requireRole } from '../../middlewares/authorize.js';
import { createTbdFeatureHandler } from '../../middlewares/gatedFeature.js';
import { validateRequest } from '../../middlewares/validate.js';
import { isPlainObject, validateNoForbiddenClientFields } from '../../utils/validators.js';

export function createCustomersRouter({ authenticate }) {
  const router = Router();
  const guardCustomer = [
    authenticate,
    requireClientType(CLIENT_TYPES.CUSTOMER_APP),
    requireRole(ROLES.CUSTOMER),
  ];

  router.get(
    '/customers/me',
    ...guardCustomer,
    createTbdFeatureHandler({ gateId: 'TD-16, TD-17', featureName: 'profil pelanggan' })
  );

  router.patch(
    '/customers/me',
    ...guardCustomer,
    validateRequest({
      body: (body) => {
        if (!isPlainObject(body)) {
          return { valid: false, errors: [{ field: 'body', message: 'Payload profil tidak valid.' }] };
        }
        const errors = validateNoForbiddenClientFields(body, [
          'role',
          'status_akun',
          'accountStatus',
          'password',
          'password_hash',
        ]);
        if (body.name !== undefined && (typeof body.name !== 'string' || body.name.trim().length < 2)) {
          errors.push({ field: 'name', message: 'Nama minimal 2 karakter.' });
        }
        if (body.gender !== undefined && body.gender !== 'L' && body.gender !== 'P') {
          errors.push({ field: 'gender', message: 'gender harus L atau P.' });
        }
        return errors.length > 0 ? { valid: false, errors } : { valid: true, value: body };
      },
    }),
    createTbdFeatureHandler({ gateId: 'TD-22', featureName: 'pembaruan profil pelanggan' })
  );

  return router;
}
