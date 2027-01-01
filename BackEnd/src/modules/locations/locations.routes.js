import { Router } from 'express';
import { CLIENT_TYPES, ROLES } from '../../config/constants.js';
import { AppError } from '../../middlewares/errorHandler.js';
import {
  requireClientType,
  requirePermission,
  requireRole,
  requireVerifiedDriver,
} from '../../middlewares/authorize.js';
import { createTbdFeatureHandler } from '../../middlewares/gatedFeature.js';
import { validateRequest } from '../../middlewares/validate.js';
import {
  isPlainObject,
  isValidIsoUtc,
  validatePositiveIntParam,
} from '../../utils/validators.js';
import { createDbHandler } from '../../utils/routeHandler.js';
import { createSosEvent, getTracking, updateLocation } from '../../services/customerDriverService.js';

export function createLocationsRouter({ authenticate, db }) {
  const router = Router();
  const live = db?.isEnabled?.() === true;
  const handle = createDbHandler(db);

  router.post(
    '/sos/events',
    authenticate,
    requireRole(ROLES.CUSTOMER, ROLES.DRIVER),
    (req, _res, next) => {
      const expectedClient = req.auth.role === ROLES.CUSTOMER
        ? CLIENT_TYPES.CUSTOMER_APP
        : CLIENT_TYPES.DRIVER_APP;
      if (req.auth.clientType !== expectedClient) {
        next(new AppError(403, 'CLIENT_TYPE_FORBIDDEN', 'Aplikasi tidak diizinkan untuk aksi ini.'));
        return;
      }
      next();
    },
    validateRequest({
      body: (body) => {
        if (!isPlainObject(body)) return { valid: false, errors: [{ field: 'body', message: 'Payload SOS tidak valid.' }] };
        const errors = [];
        if (body.orderId !== undefined && body.orderId !== null && (typeof body.orderId !== 'string' || !/^[1-9]\d*$/.test(body.orderId))) errors.push({ field: 'orderId', message: 'orderId harus integer positif.' });
        if (body.latitude !== undefined && body.latitude !== null && (typeof body.latitude !== 'number' || !Number.isFinite(body.latitude) || body.latitude < -90 || body.latitude > 90)) errors.push({ field: 'latitude', message: 'latitude harus berada pada rentang -90..90.' });
        if (body.longitude !== undefined && body.longitude !== null && (typeof body.longitude !== 'number' || !Number.isFinite(body.longitude) || body.longitude < -180 || body.longitude > 180)) errors.push({ field: 'longitude', message: 'longitude harus berada pada rentang -180..180.' });
        if ((body.latitude == null) !== (body.longitude == null)) errors.push({ field: 'coordinates', message: 'latitude dan longitude harus dikirim berpasangan.' });
        return errors.length ? { valid: false, errors } : { valid: true, value: body };
      },
    }),
    live ? handle(createSosEvent) : createTbdFeatureHandler({ gateId: 'TD-22, TD-16', featureName: 'pencatatan SOS' })
  );

  router.put(
    '/drivers/me/location',
    authenticate,
    requireClientType(CLIENT_TYPES.DRIVER_APP),
    requireRole(ROLES.DRIVER),
    requireVerifiedDriver(),
    validateRequest({
      body: (body) => {
        if (!isPlainObject(body)) {
          return { valid: false, errors: [{ field: 'body', message: 'Payload lokasi tidak valid.' }] };
        }
        const errors = [];
        if (typeof body.lat !== 'number' || !Number.isFinite(body.lat) || body.lat < -90 || body.lat > 90) {
          errors.push({ field: 'lat', message: 'lat harus berada pada rentang -90..90.' });
        }
        if (typeof body.lng !== 'number' || !Number.isFinite(body.lng) || body.lng < -180 || body.lng > 180) {
          errors.push({ field: 'lng', message: 'lng harus berada pada rentang -180..180.' });
        }
        if (
          body.accuracy !== undefined &&
          body.accuracy !== null &&
          (typeof body.accuracy !== 'number' || !Number.isFinite(body.accuracy) || body.accuracy < 0)
        ) {
          errors.push({ field: 'accuracy', message: 'accuracy harus bernilai >= 0.' });
        }
        if (
          body.heading !== undefined &&
          body.heading !== null &&
          (typeof body.heading !== 'number' || !Number.isFinite(body.heading) || body.heading < 0 || body.heading > 360)
        ) {
          errors.push({ field: 'heading', message: 'heading harus berada pada rentang 0..360.' });
        }
        if (!isValidIsoUtc(body.recordedAt)) {
          errors.push({ field: 'recordedAt', message: 'recordedAt harus berupa ISO-8601 UTC.' });
        }
        if (body.orderId !== undefined && body.orderId !== null && (typeof body.orderId !== 'string' || !/^[1-9]\d*$/.test(body.orderId))) {
          errors.push({ field: 'orderId', message: 'orderId harus berupa integer positif.' });
        }
        return errors.length > 0 ? { valid: false, errors } : { valid: true, value: body };
      },
    }),
    live
      ? handle(updateLocation)
      : createTbdFeatureHandler({ gateId: 'TD-37, TD-28, TD-16', featureName: 'pembaruan lokasi GPS driver' })
  );

  router.get(
    '/orders/:id/tracking',
    authenticate,
    requireRole(ROLES.CUSTOMER, ROLES.DRIVER, ROLES.ADMIN),
    (req, res, next) => {
      if (req.auth.role === ROLES.ADMIN) {
        requirePermission('admin.orders.read')(req, res, next);
        return;
      }
      if (req.auth.role === ROLES.DRIVER) {
        requireVerifiedDriver()(req, res, next);
        return;
      }
      next();
    },
    validateRequest({
      params: validatePositiveIntParam('id'),
    }),
    live
      ? handle(getTracking)
      : createTbdFeatureHandler({ gateId: 'TD-06, TD-07, TD-37, TD-16', featureName: 'pelacakan lokasi pesanan' })
  );

  return router;
}
