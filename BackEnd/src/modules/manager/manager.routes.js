import { Router } from 'express';
import { CLIENT_TYPES, ROLES } from '../../config/constants.js';
import {
  requireClientType,
  requireManagerReadOnly,
  requireRole,
} from '../../middlewares/authorize.js';
import { createTbdFeatureHandler } from '../../middlewares/gatedFeature.js';
import { validateRequest } from '../../middlewares/validate.js';
import { validatePaginationAndSort } from '../../utils/validators.js';

const MANAGER_REPORT_TYPES = [
  'transactions',
  'revenue',
  'commission',
  'services',
  'driver-performance',
];

const MANAGER_GROUP_BY = ['day', 'week', 'month'];

export function createManagerRouter({ authenticate }) {
  const router = Router();
  const guardManager = [
    authenticate,
    requireClientType(CLIENT_TYPES.MANAGER_WEB),
    requireRole(ROLES.MANAGER),
    requireManagerReadOnly(),
  ];

  // Enforce Manager Read-Only across the entire /manager namespace.
  router.use('/manager', ...guardManager);

  router.get(
    '/manager/dashboard',
    validateRequest({
      query: validatePaginationAndSort(),
    }),
    createTbdFeatureHandler({
      gateId: 'TD-23, TD-15, TD-16',
      featureName: 'dashboard KPI manajer read-only',
    })
  );

  router.get(
    '/manager/reports/:type',
    validateRequest({
      params: (params) =>
        MANAGER_REPORT_TYPES.includes(params?.type)
          ? { valid: true, value: params }
          : {
              valid: false,
              errors: [{ field: 'type', message: 'Tipe laporan manajer tidak didukung.' }],
            },
      query: (query = {}) => {
        const base = validatePaginationAndSort({
          requireDateRange: true,
          allowServiceCode: true,
        })(query);
        if (!base.valid) return base;
        if (query.groupBy !== undefined && !MANAGER_GROUP_BY.includes(query.groupBy)) {
          return {
            valid: false,
            errors: [{ field: 'groupBy', message: 'groupBy harus day, week, atau month.' }],
          };
        }
        return base;
      },
    }),
    createTbdFeatureHandler({
      gateId: 'TD-23, TD-15, TD-16',
      featureName: 'laporan analisis manajer read-only',
    })
  );

  // EP-MGR-003: Export stays strictly denied (403) until TD-10 / TD-23 / TD-29 are approved.
  router.get(
    '/manager/reports/:type/export',
    validateRequest({
      params: (params) =>
        MANAGER_REPORT_TYPES.includes(params?.type)
          ? { valid: true, value: params }
          : {
              valid: false,
              errors: [{ field: 'type', message: 'Tipe laporan manajer tidak didukung.' }],
            },
    }),
    createTbdFeatureHandler({
      gateId: 'TD-10, TD-23, TD-29',
      featureName: 'ekspor laporan manajemen',
      statusCode: 403,
      code: 'REPORT_EXPORT_NOT_AUTHORIZED',
      message: 'Fitur ekspor laporan manajemen belum diaktifkan.',
    })
  );

  return router;
}
