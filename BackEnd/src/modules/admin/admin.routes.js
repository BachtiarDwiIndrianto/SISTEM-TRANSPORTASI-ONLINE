import { Router } from 'express';
import {
  CLIENT_TYPES,
  DRIVER_AVAILABILITY_STATUSES,
  DRIVER_VERIFICATION_STATUSES,
  ORDER_STATUSES,
  PAYMENT_METHODS,
  PAYMENT_STATUSES,
  ROLES,
  SERVICE_CODES,
} from '../../config/constants.js';
import {
  requireClientType,
  requirePermission,
  requireRole,
} from '../../middlewares/authorize.js';
import { createTbdFeatureHandler } from '../../middlewares/gatedFeature.js';
import { validateRequest } from '../../middlewares/validate.js';
import {
  isPlainObject,
  validateNoForbiddenClientFields,
  validatePaginationAndSort,
  validatePositiveIntParam,
} from '../../utils/validators.js';

const ADMIN_REPORT_TYPES = ['orders', 'verifications', 'complaints', 'services'];
const ADMIN_MANAGED_USER_STATUSES = ['ACTIVE', 'SUSPENDED', 'BLOCKED'];

export function createAdminRouter({ authenticate }) {
  const router = Router();
  const guardAdmin = [
    authenticate,
    requireClientType(CLIENT_TYPES.ADMIN_WEB),
    requireRole(ROLES.ADMIN),
  ];

  router.get(
    '/admin/dashboard',
    ...guardAdmin,
    requirePermission('admin.dashboard.read'),
    validateRequest({
      query: validatePaginationAndSort(),
    }),
    createTbdFeatureHandler({ gateId: 'TD-29, TD-16', featureName: 'ringkasan dashboard admin' })
  );

  router.get(
    '/admin/orders',
    ...guardAdmin,
    requirePermission('admin.orders.read'),
    validateRequest({
      query: validatePaginationAndSort({
        allowedStatuses: ORDER_STATUSES,
        allowedSortBy: ['orderedAt', 'waktu_pesan', 'status'],
        allowServiceCode: true,
      }),
    }),
    createTbdFeatureHandler({ gateId: 'TD-29, TD-16', featureName: 'daftar pesanan admin' })
  );

  router.get(
    '/admin/payments',
    ...guardAdmin,
    requirePermission('admin.payments.read'),
    validateRequest({
      query: (query = {}) => {
        const base = validatePaginationAndSort({ allowedStatuses: PAYMENT_STATUSES })(query);
        if (!base.valid) return base;
        if (query.method !== undefined && query.method !== PAYMENT_METHODS.CASH) {
          return {
            valid: false,
            errors: [{ field: 'method', message: 'MVP hanya mendukung filter method CASH.' }],
          };
        }
        return base;
      },
    }),
    createTbdFeatureHandler({ gateId: 'TD-29, TD-16', featureName: 'daftar pembayaran admin' })
  );

  router.get(
    '/admin/reports/:type',
    ...guardAdmin,
    requirePermission('admin.reports.read'),
    validateRequest({
      params: (params) =>
        ADMIN_REPORT_TYPES.includes(params?.type)
          ? { valid: true, value: params }
          : {
              valid: false,
              errors: [{ field: 'type', message: 'Tipe laporan admin tidak didukung.' }],
            },
      query: validatePaginationAndSort({ requireDateRange: true }),
    }),
    createTbdFeatureHandler({ gateId: 'TD-29, TD-16', featureName: 'laporan operasional admin' })
  );

  router.get(
    '/admin/users',
    ...guardAdmin,
    requirePermission('admin.users.read'),
    validateRequest({
      query: (query = {}) => {
        const base = validatePaginationAndSort({
          allowedStatuses: ['PENDING_OTP', ...ADMIN_MANAGED_USER_STATUSES],
        })(query);
        if (!base.valid) return base;
        if (
          query.role !== undefined &&
          query.role !== ROLES.CUSTOMER &&
          query.role !== ROLES.DRIVER
        ) {
          return {
            valid: false,
            errors: [{ field: 'role', message: 'Filter role hanya customer atau driver.' }],
          };
        }
        return base;
      },
    }),
    createTbdFeatureHandler({ gateId: 'TD-29, TD-16', featureName: 'daftar pengguna admin' })
  );

  router.patch(
    '/admin/users/:id',
    ...guardAdmin,
    requirePermission('admin.users.manage_status'),
    validateRequest({
      params: validatePositiveIntParam('id'),
      body: (body) => {
        if (!isPlainObject(body)) {
          return { valid: false, errors: [{ field: 'body', message: 'Payload status pengguna tidak valid.' }] };
        }
        const errors = validateNoForbiddenClientFields(body, ['role', 'password', 'password_hash']);
        if (!ADMIN_MANAGED_USER_STATUSES.includes(body.accountStatus)) {
          errors.push({
            field: 'accountStatus',
            message: 'accountStatus harus ACTIVE, SUSPENDED, atau BLOCKED.',
          });
        }
        if (typeof body.reason !== 'string' || !body.reason.trim()) {
          errors.push({ field: 'reason', message: 'reason wajib diisi.' });
        }
        return errors.length > 0 ? { valid: false, errors } : { valid: true, value: body };
      },
    }),
    createTbdFeatureHandler({ gateId: 'TD-29, TD-16', featureName: 'perubahan status akun pengguna' })
  );

  router.get(
    '/admin/drivers',
    ...guardAdmin,
    requirePermission('admin.drivers.read'),
    validateRequest({
      query: (query = {}) => {
        const base = validatePaginationAndSort()(query);
        if (!base.valid) return base;
        const errors = [];
        if (
          query.verificationStatus !== undefined &&
          !DRIVER_VERIFICATION_STATUSES.includes(query.verificationStatus)
        ) {
          errors.push({ field: 'verificationStatus', message: 'verificationStatus tidak valid.' });
        }
        if (
          query.availabilityStatus !== undefined &&
          !DRIVER_AVAILABILITY_STATUSES.includes(query.availabilityStatus)
        ) {
          errors.push({ field: 'availabilityStatus', message: 'availabilityStatus tidak valid.' });
        }
        return errors.length > 0 ? { valid: false, errors } : base;
      },
    }),
    createTbdFeatureHandler({ gateId: 'TD-29, TD-16', featureName: 'daftar profil driver admin' })
  );

  router.get(
    '/admin/driver-verifications',
    ...guardAdmin,
    requirePermission('admin.driver_verification.read'),
    validateRequest({
      query: validatePaginationAndSort({ allowedStatuses: DRIVER_VERIFICATION_STATUSES }),
    }),
    createTbdFeatureHandler({ gateId: 'TD-29, TD-16', featureName: 'antrean verifikasi driver' })
  );

  router.get(
    '/admin/driver-verifications/:id/documents/:docId/file',
    ...guardAdmin,
    requirePermission('admin.driver_verification.read'),
    validateRequest({
      params: (params) => {
        const idCheck = validatePositiveIntParam('id')(params);
        if (!idCheck.valid) return idCheck;
        return validatePositiveIntParam('docId')(params);
      },
    }),
    createTbdFeatureHandler({ gateId: 'TD-27, TD-29', featureName: 'akses berkas dokumen privat driver' })
  );

  router.post(
    '/admin/driver-verifications/:id/decision',
    ...guardAdmin,
    requirePermission('admin.driver_verification.decide'),
    validateRequest({
      params: validatePositiveIntParam('id'),
      body: (body) => {
        if (!isPlainObject(body)) {
          return { valid: false, errors: [{ field: 'body', message: 'Payload keputusan verifikasi tidak valid.' }] };
        }
        const errors = [];
        if (body.decision !== 'APPROVED' && body.decision !== 'REJECTED') {
          errors.push({ field: 'decision', message: 'decision harus APPROVED atau REJECTED.' });
        }
        if (body.decision === 'REJECTED' && (typeof body.reason !== 'string' || !body.reason.trim())) {
          errors.push({
            field: 'reason',
            message: 'Alasan penolakan (reason) wajib diisi saat decision = REJECTED.',
          });
        }
        return errors.length > 0 ? { valid: false, errors } : { valid: true, value: body };
      },
    }),
    createTbdFeatureHandler({ gateId: 'TD-29, TD-36, TD-16', featureName: 'keputusan verifikasi driver' })
  );

  router.patch(
    '/admin/services/:id',
    ...guardAdmin,
    requirePermission('admin.services.manage'),
    validateRequest({
      params: validatePositiveIntParam('id'),
      body: (body) => {
        if (!isPlainObject(body)) {
          return { valid: false, errors: [{ field: 'body', message: 'Payload layanan tidak valid.' }] };
        }
        const errors = [];
        if (body.code !== undefined && !SERVICE_CODES.includes(body.code)) {
          errors.push({ field: 'code', message: 'code layanan tidak valid.' });
        }
        if (body.isActive !== undefined && typeof body.isActive !== 'boolean') {
          errors.push({ field: 'isActive', message: 'isActive harus boolean.' });
        }
        return errors.length > 0 ? { valid: false, errors } : { valid: true, value: body };
      },
    }),
    createTbdFeatureHandler({ gateId: 'TD-29, TD-16', featureName: 'pengelolaan status layanan' })
  );

  router.patch(
    '/admin/pricing/:id',
    ...guardAdmin,
    requirePermission('admin.pricing.manage'),
    validateRequest({
      params: validatePositiveIntParam('id'),
      body: (body) => {
        if (!isPlainObject(body)) {
          return { valid: false, errors: [{ field: 'body', message: 'Payload tarif tidak valid.' }] };
        }
        const errors = [];
        for (const field of ['baseFare', 'perKmFare', 'perMinuteFare', 'minimumFare']) {
          if (
            body[field] !== undefined &&
            (typeof body[field] !== 'number' || !Number.isFinite(body[field]) || body[field] < 0)
          ) {
            errors.push({ field, message: `${field} harus berupa angka >= 0.` });
          }
        }
        return errors.length > 0 ? { valid: false, errors } : { valid: true, value: body };
      },
    }),
    createTbdFeatureHandler({ gateId: 'TD-11, TD-29', featureName: 'pengelolaan parameter tarif' })
  );

  // EP-ADM-013: Strictly disabled until TD-32 (PRD_S:D-21) is approved.
  router.get(
    '/admin/activity-flags',
    ...guardAdmin,
    createTbdFeatureHandler({
      gateId: 'TD-32',
      featureName: 'pemantauan aktivitas mencurigakan',
      statusCode: 501,
      code: 'FEATURE_NOT_ENABLED_TBD',
      message:
        'Fitur pemantauan aktivitas mencurigakan belum diaktifkan sebelum keputusan ruang lingkup TD-32 disahkan.',
    })
  );

  return router;
}
