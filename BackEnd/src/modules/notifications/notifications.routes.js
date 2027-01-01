import { Router } from 'express';
import { createTbdFeatureHandler } from '../../middlewares/gatedFeature.js';
import { validateRequest } from '../../middlewares/validate.js';
import {
  isPlainObject,
  validatePaginationAndSort,
  validatePositiveIntParam,
} from '../../utils/validators.js';
import { createDbHandler } from '../../utils/routeHandler.js';
import { listNotifications, markNotificationRead, registerDriverPushToken, unregisterDriverPushToken } from '../../services/customerDriverService.js';

export function createNotificationsRouter({ authenticate, db }) {
  const router = Router();
  const live = db?.isEnabled?.() === true;
  const handle = createDbHandler(db);

  router.put('/notifications/device-token', authenticate, validateRequest({ body: (body) => {
    const errors = [];
    if (!isPlainObject(body) || typeof body.token !== 'string' || body.token.length < 20 || body.token.length > 4096) errors.push({ field: 'token', message: 'Token perangkat tidak valid.' });
    if (typeof body?.deviceId !== 'string' || !/^[A-Za-z0-9._:-]{8,120}$/.test(body.deviceId)) errors.push({ field: 'deviceId', message: 'ID perangkat tidak valid.' });
    if (!['android', 'ios'].includes(body?.platform)) errors.push({ field: 'platform', message: 'Platform harus android atau ios.' });
    return errors.length ? { valid: false, errors } : { valid: true, value: body };
  } }), live ? handle(registerDriverPushToken) : createTbdFeatureHandler({ gateId: 'TD-18, TD-16', featureName: 'registrasi token push Driver' }));

  router.delete('/notifications/device-token', authenticate, validateRequest({ body: (body) => {
    if (!isPlainObject(body) || typeof body.deviceId !== 'string' || !/^[A-Za-z0-9._:-]{8,120}$/.test(body.deviceId)) return { valid: false, errors: [{ field: 'deviceId', message: 'ID perangkat tidak valid.' }] };
    return { valid: true, value: body };
  } }), live ? handle(unregisterDriverPushToken) : createTbdFeatureHandler({ gateId: 'TD-18, TD-16', featureName: 'pencabutan token push Driver' }));

  router.get(
    '/notifications',
    authenticate,
    validateRequest({
      query: (query = {}) => {
        const base = validatePaginationAndSort()(query);
        if (!base.valid) return base;
        if (
          query.isRead !== undefined &&
          query.isRead !== 'true' &&
          query.isRead !== 'false'
        ) {
          return {
            valid: false,
            errors: [{ field: 'isRead', message: 'isRead harus true atau false.' }],
          };
        }
        return base;
      },
    }),
    live
      ? handle(listNotifications)
      : createTbdFeatureHandler({ gateId: 'TD-18, TD-16', featureName: 'daftar notifikasi in-app' })
  );

  router.patch(
    '/notifications/:id',
    authenticate,
    validateRequest({
      params: validatePositiveIntParam('id'),
      body: (body) => {
        if (!isPlainObject(body) || body.isRead !== true) {
          return {
            valid: false,
            errors: [{ field: 'isRead', message: 'isRead harus bernilai boolean true.' }],
          };
        }
        return { valid: true, value: body };
      },
    }),
    live
      ? handle(markNotificationRead)
      : createTbdFeatureHandler({ gateId: 'TD-18, TD-16', featureName: 'penandaan notifikasi dibaca' })
  );

  router.patch(
    '/notifications/:id/read',
    authenticate,
    validateRequest({
      params: validatePositiveIntParam('id'),
    }),
    live
      ? handle(markNotificationRead)
      : createTbdFeatureHandler({ gateId: 'TD-18, TD-16', featureName: 'penandaan notifikasi dibaca' })
  );

  return router;
}
