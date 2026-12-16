import { Router } from 'express';
import {
  CLIENT_TYPES,
  DRIVER_AVAILABILITY_STATUSES,
  ROLES,
} from '../../config/constants.js';
import {
  requireClientType,
  requireRole,
  requireVerifiedDriver,
} from '../../middlewares/authorize.js';
import { createTbdFeatureHandler } from '../../middlewares/gatedFeature.js';
import { validateRequest } from '../../middlewares/validate.js';
import { isPlainObject, validateDocumentPayload } from '../../utils/validators.js';
import { createDbHandler } from '../../utils/routeHandler.js';
import {
  getDriverProfile,
  getVerification,
  submitDocument,
  updateDriverAvailability,
} from '../../services/customerDriverService.js';

export function createDriversRouter({ authenticate, db }) {
  const router = Router();
  const live = db?.isEnabled?.() === true;
  const handle = createDbHandler(db);
  const guardDriver = [
    authenticate,
    requireClientType(CLIENT_TYPES.DRIVER_APP),
    requireRole(ROLES.DRIVER),
  ];

  router.post(
    '/drivers/registrations',
    ...guardDriver,
    createTbdFeatureHandler({ gateId: 'TD-16, TD-17', featureName: 'registrasi profil driver' })
  );

  router.get(
    '/drivers/me',
    ...guardDriver,
    live
      ? handle(getDriverProfile)
      : createTbdFeatureHandler({ gateId: 'TD-16, TD-17', featureName: 'profil dan status driver' })
  );

  router.patch(
    '/drivers/me/availability',
    ...guardDriver,
    requireVerifiedDriver(),
    validateRequest({
      body: (body) => {
        if (!isPlainObject(body)) {
          return { valid: false, errors: [{ field: 'body', message: 'Payload ketersediaan tidak valid.' }] };
        }
        const errors = [];
        if (!DRIVER_AVAILABILITY_STATUSES.includes(body.availabilityStatus)) {
          errors.push({
            field: 'availabilityStatus',
            message: 'availabilityStatus hanya boleh ONLINE atau OFFLINE.',
          });
        }
        if (body.vehicleId !== undefined && (typeof body.vehicleId !== 'string' || !/^[1-9]\d*$/.test(body.vehicleId))) {
          errors.push({ field: 'vehicleId', message: 'vehicleId harus berupa ID integer positif.' });
        }
        return errors.length > 0 ? { valid: false, errors } : { valid: true, value: body };
      },
    }),
    live
      ? handle(updateDriverAvailability)
      : createTbdFeatureHandler({ gateId: 'TD-36, TD-37', featureName: 'status Online/Offline driver' })
  );

  router.post(
    '/drivers/me/documents',
    ...guardDriver,
    validateRequest({
      body: validateDocumentPayload,
    }),
    live
      ? handle(submitDocument)
      : createTbdFeatureHandler({ gateId: 'TD-27, TD-16', featureName: 'unggah dokumen persyaratan driver' })
  );

  router.get(
    '/drivers/me/verification',
    ...guardDriver,
    live
      ? handle(getVerification)
      : createTbdFeatureHandler({ gateId: 'TD-16, TD-17', featureName: 'status verifikasi driver' })
  );

  return router;
}
