import { Router } from 'express';
import { createTbdFeatureHandler } from '../../middlewares/gatedFeature.js';
import { validateRequest } from '../../middlewares/validate.js';
import {
  isPlainObject,
  validatePaginationAndSort,
  validatePositiveIntParam,
} from '../../utils/validators.js';

export function createNotificationsRouter({ authenticate }) {
  const router = Router();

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
    createTbdFeatureHandler({ gateId: 'TD-18, TD-16', featureName: 'daftar notifikasi in-app' })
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
    createTbdFeatureHandler({ gateId: 'TD-18, TD-16', featureName: 'penandaan notifikasi dibaca' })
  );

  return router;
}
