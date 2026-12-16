import { Router } from 'express';
import { CLIENT_TYPES, ROLES } from '../../config/constants.js';
import { requireClientType, requireRole } from '../../middlewares/authorize.js';
import { createTbdFeatureHandler } from '../../middlewares/gatedFeature.js';
import { validateRequest } from '../../middlewares/validate.js';
import { isPlainObject } from '../../utils/validators.js';
import { createDbHandler } from '../../utils/routeHandler.js';
import { createVehicle, listVehicles } from '../../services/customerDriverService.js';

const LEGACY_SERVICE_VEHICLE_MAP = Object.freeze({
  OJEK: 'MOTOR',
  MOBIL: 'MOBIL',
});

export function createVehiclesRouter({ authenticate, db }) {
  const router = Router();
  const live = db?.isEnabled?.() === true;
  const handle = createDbHandler(db);
  const guardDriver = [
    authenticate,
    requireClientType(CLIENT_TYPES.DRIVER_APP),
    requireRole(ROLES.DRIVER),
  ];

  router.post(
    '/drivers/me/vehicles',
    ...guardDriver,
    validateRequest({
      body: (body) => {
        if (!isPlainObject(body)) {
          return { valid: false, errors: [{ field: 'body', message: 'Payload kendaraan tidak valid.' }] };
        }
        const errors = [];
        const expectedVehicleType = LEGACY_SERVICE_VEHICLE_MAP[body.serviceCode];
        if (!expectedVehicleType) {
          errors.push({
            field: 'serviceCode',
            message: 'Pendaftaran kendaraan MVP hanya mendukung OJEK atau MOBIL (CR001-TBD-03).',
          });
        } else if (body.vehicleType !== expectedVehicleType) {
          errors.push({
            field: 'vehicleType',
            message: `vehicleType untuk ${body.serviceCode} harus ${expectedVehicleType}.`,
          });
        }
        if (typeof body.brandModel !== 'string' || body.brandModel.trim().length < 2) {
          errors.push({ field: 'brandModel', message: 'brandModel wajib diisi.' });
        }
        if (typeof body.plateNumber !== 'string' || body.plateNumber.trim().length < 4) {
          errors.push({ field: 'plateNumber', message: 'plateNumber wajib diisi.' });
        }
        if (typeof body.stnkNumber !== 'string' || body.stnkNumber.trim().length < 4) {
          errors.push({ field: 'stnkNumber', message: 'stnkNumber wajib diisi.' });
        }
        return errors.length > 0 ? { valid: false, errors } : { valid: true, value: body };
      },
    }),
    live
      ? handle(createVehicle)
      : createTbdFeatureHandler({ gateId: 'TD-36, TD-16', featureName: 'pendaftaran kendaraan driver' })
  );

  router.get(
    '/drivers/me/vehicles',
    ...guardDriver,
    live
      ? handle(listVehicles)
      : createTbdFeatureHandler({ gateId: 'TD-36, TD-16', featureName: 'daftar kendaraan driver' })
  );

  return router;
}
