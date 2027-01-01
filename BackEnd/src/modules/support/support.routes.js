import { Router } from 'express';
import { CLIENT_TYPES, ROLES } from '../../config/constants.js';
import {
  requireClientType,
  requirePermission,
  requireRole,
} from '../../middlewares/authorize.js';
import { createTbdFeatureHandler } from '../../middlewares/gatedFeature.js';
import { createDbHandler } from '../../utils/routeHandler.js';
import { validateRequest } from '../../middlewares/validate.js';
import {
  isPlainObject,
  validatePaginationAndSort,
  validatePositiveIntParam,
} from '../../utils/validators.js';
import { listAdminComplaints, updateAdminComplaint } from '../../services/adminService.js';
import {
  createSupportComplaint,
  listAdminSosEvents,
  listAdminSupportAudit,
  listSupportComplaints,
  updateAdminSosEvent,
} from '../../services/supportService.js';

const COMPLAINT_STATUSES = ['OPEN', 'IN_PROGRESS', 'RESOLVED', 'CLOSED', 'REJECTED'];
const SOS_STATUSES = ['OPEN', 'ACKNOWLEDGED', 'RESOLVED', 'CANCELLED'];

export function createSupportRouter({ authenticate, db }) {
  const router = Router();
  const live = db?.isEnabled?.() === true;
  const handle = createDbHandler(db);

  router.get(
    '/support/complaints',
    authenticate,
    requireRole(ROLES.CUSTOMER, ROLES.DRIVER),
    validateRequest({
      query: (query = {}) => {
        const base = validatePaginationAndSort()(query);
        if (!base.valid) return base;
        if (query.orderId !== undefined && !/^[1-9]\d*$/.test(query.orderId)) {
          return { valid: false, errors: [{ field: 'orderId', message: 'orderId harus integer positif.' }] };
        }
        return { valid: true, value: { ...base.value, ...(query.orderId ? { orderId: query.orderId } : {}) } };
      },
    }),
    live ? handle(listSupportComplaints) : createTbdFeatureHandler({ gateId: 'TD-21, TD-16', featureName: 'riwayat keluhan pengguna' })
  );

  router.post(
    '/support/complaints',
    authenticate,
    requireRole(ROLES.CUSTOMER, ROLES.DRIVER),
    validateRequest({
      body: (body) => {
        if (!isPlainObject(body)) return { valid: false, errors: [{ field: 'body', message: 'Payload keluhan tidak valid.' }] };
        const errors = [];
        if (typeof body.category !== 'string' || !body.category.trim() || body.category.trim().length > 160) errors.push({ field: 'category', message: 'category wajib diisi dan maksimal 160 karakter.' });
        if (typeof body.description !== 'string' || body.description.trim().length < 5 || body.description.trim().length > 5000) errors.push({ field: 'description', message: 'description wajib 5 sampai 5000 karakter.' });
        if (body.orderId !== undefined && (typeof body.orderId !== 'string' || !/^[1-9]\d*$/.test(body.orderId))) errors.push({ field: 'orderId', message: 'orderId harus integer positif.' });
        return errors.length ? { valid: false, errors } : { valid: true, value: body };
      },
    }),
    live ? handle(createSupportComplaint) : createTbdFeatureHandler({ gateId: 'TD-21, TD-16', featureName: 'pengajuan keluhan in-app' })
  );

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

  // Keep the order-scoped endpoint as a convenience alias for the general ticket route.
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
    (req, _res, next) => { req.body.orderId = req.params.id; next(); },
    live ? handle(createSupportComplaint) : createTbdFeatureHandler({ gateId: 'TD-21, TD-16', featureName: 'pengajuan keluhan untuk pesanan' })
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
    live ? handle(listAdminComplaints) : createTbdFeatureHandler({ gateId: 'TD-21, TD-29', featureName: 'antrean keluhan admin' })
  );

  router.get(
    '/admin/:kind/:id/audit',
    authenticate,
    requireClientType(CLIENT_TYPES.ADMIN_WEB),
    requireRole(ROLES.ADMIN),
    requirePermission('admin.complaints.read'),
    validateRequest({ params: (params) => {
      const idResult = validatePositiveIntParam('id')(params);
      return idResult.valid && ['complaints', 'sos-events'].includes(params.kind)
        ? { valid: true, value: params }
        : { valid: false, errors: idResult.valid ? [{ field: 'kind', message: 'Jenis tiket tidak valid.' }] : idResult.errors };
    } }),
    live ? handle(listAdminSupportAudit) : createTbdFeatureHandler({ gateId: 'TD-21, TD-29', featureName: 'riwayat audit tiket Admin' })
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
        if (body.status !== undefined && !['IN_PROGRESS', 'RESOLVED', 'CLOSED', 'REJECTED'].includes(body.status)) {
          errors.push({ field: 'status', message: 'Status tindak lanjut keluhan tidak valid.' });
        }
        if (body.status === undefined && typeof body.assignedToMe !== 'boolean') errors.push({ field: 'status', message: 'Status atau perubahan penanggung jawab wajib diisi.' });
        if (body.assignedToMe !== undefined && typeof body.assignedToMe !== 'boolean') errors.push({ field: 'assignedToMe', message: 'assignedToMe harus boolean.' });
        if (
          ['RESOLVED', 'CLOSED', 'REJECTED'].includes(body.status) &&
          (typeof body.resolutionNote !== 'string' || !body.resolutionNote.trim())
        ) {
          errors.push({ field: 'resolutionNote', message: 'resolutionNote wajib diisi saat menutup/menolak keluhan.' });
        }
        if (body.resolutionNote !== undefined && (typeof body.resolutionNote !== 'string' || body.resolutionNote.trim().length > 1000)) errors.push({ field: 'resolutionNote', message: 'Catatan maksimal 1000 karakter.' });
        return errors.length > 0 ? { valid: false, errors } : { valid: true, value: body };
      },
    }),
    live ? handle(updateAdminComplaint) : createTbdFeatureHandler({ gateId: 'TD-21, TD-29', featureName: 'tindak lanjut keluhan admin' })
  );

  router.get(
    '/admin/sos-events',
    authenticate,
    requireClientType(CLIENT_TYPES.ADMIN_WEB),
    requireRole(ROLES.ADMIN),
    requirePermission('admin.complaints.read'),
    validateRequest({
      query: validatePaginationAndSort({ allowedStatuses: SOS_STATUSES }),
    }),
    live ? handle(listAdminSosEvents) : createTbdFeatureHandler({ gateId: 'TD-18, TD-29', featureName: 'antrean SOS Admin' })
  );

  router.patch(
    '/admin/sos-events/:id',
    authenticate,
    requireClientType(CLIENT_TYPES.ADMIN_WEB),
    requireRole(ROLES.ADMIN),
    requirePermission('admin.complaints.manage'),
    validateRequest({
      params: validatePositiveIntParam('id'),
      body: (body) => {
        if (!isPlainObject(body)) return { valid: false, errors: [{ field: 'body', message: 'Payload tindak lanjut SOS tidak valid.' }] };
        const errors = [];
        if (!['ACKNOWLEDGED', 'RESOLVED', 'CANCELLED'].includes(body.status)) {
          if (body.status !== undefined) errors.push({ field: 'status', message: 'Status tindak lanjut SOS tidak valid.' });
        }
        if (body.status === undefined && typeof body.assignedToMe !== 'boolean') errors.push({ field: 'status', message: 'Status atau perubahan penanggung jawab wajib diisi.' });
        if (body.assignedToMe !== undefined && typeof body.assignedToMe !== 'boolean') errors.push({ field: 'assignedToMe', message: 'assignedToMe harus boolean.' });
        if (body.resolutionNote !== undefined && (typeof body.resolutionNote !== 'string' || body.resolutionNote.trim().length > 1000)) {
          errors.push({ field: 'resolutionNote', message: 'Catatan maksimal 1000 karakter.' });
        }
        if (body.status === 'RESOLVED' && (typeof body.resolutionNote !== 'string' || !body.resolutionNote.trim())) {
          errors.push({ field: 'resolutionNote', message: 'Catatan tindak lanjut wajib diisi saat menyelesaikan SOS.' });
        }
        return errors.length ? { valid: false, errors } : { valid: true, value: body };
      },
    }),
    live ? handle(updateAdminSosEvent) : createTbdFeatureHandler({ gateId: 'TD-18, TD-29', featureName: 'tindak lanjut SOS Admin' })
  );

  return router;
}
