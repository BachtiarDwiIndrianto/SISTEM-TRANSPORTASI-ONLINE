import { Router } from 'express';
import { CLIENT_TYPES, ROLES } from '../../config/constants.js';
import {
  requireClientType,
  requirePermission,
  requireRole,
} from '../../middlewares/authorize.js';
import { createTbdFeatureHandler } from '../../middlewares/gatedFeature.js';
import { validateRequest } from '../../middlewares/validate.js';
import {
  isPlainObject,
  validatePaginationAndSort,
  validatePositiveIntParam,
} from '../../utils/validators.js';

const COMPLAINT_STATUSES = ['OPEN', 'IN_PROGRESS', 'RESOLVED', 'CLOSED', 'REJECTED'];

export function createSupportRouter({ authenticate }) {
  const router = Router();

  // EP-SUP-001: Returns structured nulls when TD-22 support config is not configured (never fake numbers).
  router.get(
    '/support/config',
    authenticate,
    requireRole(ROLES.CUSTOMER, ROLES.DRIVER),
    (req, res) => {
      res.status(200).json({
        data: {
          configKey: 'CUSTOMER_ACTIVE_ORDER_HELP',
          supportChannel: {
            type: null,
            contactValue: null,
          },
          emergencyNumber: null,
          isConfigured: false,
        },
        meta: {
          requestId: req.requestId,
        },
      });
    }
  );

  // EP-SUP-002: Gated until TD-21 (PRD_S:D-24) resolves complaint submission scope.
  router.post(
    '/orders/:id/complaints',
    authenticate,
    requireRole(ROLES.CUSTOMER, ROLES.DRIVER),
    validateRequest({
      params: validatePositiveIntParam('id'),
      body: (body) => {
        if (!isPlainObject(body)) {
          return { valid: false, errors: [{ field: 'body', message: 'Payload keluhan tidak valid.' }] };
        }
        const errors = [];
        if (typeof body.category !== 'string' || !body.category.trim()) {
          errors.push({ field: 'category', message: 'category wajib diisi.' });
        }
        if (typeof body.description !== 'string' || body.description.trim().length < 5) {
          errors.push({ field: 'description', message: 'description minimal 5 karakter.' });
        }
        return errors.length > 0 ? { valid: false, errors } : { valid: true, value: body };
      },
    }),
    createTbdFeatureHandler({
      gateId: 'TD-21',
      featureName: 'pengajuan keluhan in-app',
      statusCode: 403,
      code: 'COMPLAINT_SUBMISSION_NOT_ENABLED',
      message: 'Pengajuan keluhan in-app belum diaktifkan sebelum keputusan TD-21 disahkan.',
    })
  );

  router.get(
    '/admin/complaints',
    authenticate,
    requireClientType(CLIENT_TYPES.ADMIN_WEB),
    requireRole(ROLES.ADMIN),
    requirePermission('admin.complaints.read'),
    validateRequest({
      query: validatePaginationAndSort({ allowedStatuses: COMPLAINT_STATUSES }),
    }),
    createTbdFeatureHandler({ gateId: 'TD-21, TD-29', featureName: 'antrean keluhan admin' })
  );

  router.patch(
    '/admin/complaints/:id',
    authenticate,
    requireClientType(CLIENT_TYPES.ADMIN_WEB),
    requireRole(ROLES.ADMIN),
    requirePermission('admin.complaints.manage'),
    validateRequest({
      params: validatePositiveIntParam('id'),
      body: (body) => {
        if (!isPlainObject(body)) {
          return { valid: false, errors: [{ field: 'body', message: 'Payload tindak lanjut tidak valid.' }] };
        }
        const errors = [];
        if (!['IN_PROGRESS', 'RESOLVED', 'CLOSED', 'REJECTED'].includes(body.status)) {
          errors.push({ field: 'status', message: 'Status tindak lanjut keluhan tidak valid.' });
        }
        if (
          ['RESOLVED', 'CLOSED', 'REJECTED'].includes(body.status) &&
          (typeof body.resolutionNote !== 'string' || !body.resolutionNote.trim())
        ) {
          errors.push({ field: 'resolutionNote', message: 'resolutionNote wajib diisi saat menutup/menolak keluhan.' });
        }
        return errors.length > 0 ? { valid: false, errors } : { valid: true, value: body };
      },
    }),
    createTbdFeatureHandler({ gateId: 'TD-21, TD-29', featureName: 'tindak lanjut keluhan admin' })
  );

  return router;
}
