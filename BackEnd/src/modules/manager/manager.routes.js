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
import { createDbHandler } from '../../utils/routeHandler.js';
import {
  getManagerCompanyReport,
  getManagerAreaPriority,
  getManagerCustomerAnalytics,
  getManagerDashboard,
  getManagerDriverAnalytics,
  getManagerMerchantPerformance,
  getManagerNotifications,
  getManagerPromoPerformance,
  getManagerRevenueReport,
  getManagerTransactionReport,
  getManagerWarehouseOverview,
} from '../../services/managerService.js';
import { listManagerSupportEvents } from '../../services/supportService.js';

const MANAGER_REPORT_TYPES = [
  'transactions',
  'revenue',
  'commission',
  'services',
  'driver-performance',
  'customer-performance',
  'area-priority',
  'company',
  'merchant-performance',
  'promo-performance',
];

const MANAGER_GROUP_BY = ['day', 'week', 'month'];

export function createManagerRouter({ authenticate, db }) {
  const router = Router();
  const live = db?.isEnabled?.() === true;
  const handle = createDbHandler(db);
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
    live
      ? handle(getManagerDashboard)
      : createTbdFeatureHandler({
          gateId: 'TD-23, TD-16',
          featureName: 'dashboard agregat manajer read-only',
        })
  );

  router.get(
    '/manager/warehouse/overview',
    live
      ? handle(getManagerWarehouseOverview)
      : createTbdFeatureHandler({ gateId: 'TD-23, TD-16', featureName: 'ringkasan data warehouse manajer' })
  );

  router.get(
    '/manager/notifications',
    validateRequest({ query: validatePaginationAndSort() }),
    live ? handle(getManagerNotifications) : createTbdFeatureHandler({ gateId: 'TD-18, TD-16', featureName: 'notifikasi manajer' })
  );

  router.get(
    '/manager/support-events',
    validateRequest({ query: validatePaginationAndSort() }),
    live ? handle(listManagerSupportEvents) : createTbdFeatureHandler({ gateId: 'TD-18, TD-21, TD-23, TD-16', featureName: 'ringkasan SOS dan keluhan read-only manajer' })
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
    live
      ? (req, res, next) => {
          const handlers = {
            transactions: getManagerTransactionReport,
            'driver-performance': getManagerDriverAnalytics,
            'customer-performance': getManagerCustomerAnalytics,
            'area-priority': getManagerAreaPriority,
            revenue: getManagerRevenueReport,
            company: getManagerCompanyReport,
            'merchant-performance': getManagerMerchantPerformance,
            'promo-performance': getManagerPromoPerformance,
          };
          const handler = handlers[req.params.type];
          if (handler) return handle(handler)(req, res, next);
          return createTbdFeatureHandler({ gateId: 'TD-23, TD-16', featureName: 'laporan finansial atau KPI manajer' })(req, res, next);
        }
      : createTbdFeatureHandler({
          gateId: 'TD-23, TD-16',
          featureName: 'laporan agregat manajer read-only',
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
