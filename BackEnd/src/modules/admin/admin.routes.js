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
import { createDbHandler } from '../../utils/routeHandler.js';
import {
  decideAdminDriverVerification,
  getAdminDashboard,
  getAdminDriverDetail,
  getAdminOrderDetail,
  getAdminReports,
  getAdminServices,
  getAdminUserDetail,
  listAdminNotifications,
  listAdminDrivers,
  listAdminDriverVerifications,
  listAdminPayments,
  listAdminUsers,
  listAdminMerchants,
  createAdminMerchant,
  updateAdminMerchant,
  listAdminMenus,
  createAdminMenu,
  updateAdminMenu,
  listAdminPromotions,
  createAdminPromotion,
  updateAdminPromotion,
  updateAdminUserStatus,
  getAdminDecisionSupport,
  advanceAdminFoodOrder,
} from '../../services/adminService.js';
import { listOrders } from '../../services/orderService.js';
import { listPaymentProviderEvents } from '../../services/checkoutService.js';
import { validateRequest } from '../../middlewares/validate.js';
import {
  isPlainObject,
  validateNoForbiddenClientFields,
  validatePaginationAndSort,
  validatePositiveIntParam,
} from '../../utils/validators.js';

const ADMIN_REPORT_TYPES = ['orders', 'verifications', 'complaints', 'services'];
const ADMIN_MANAGED_USER_STATUSES = ['ACTIVE', 'SUSPENDED', 'BLOCKED'];

function validateMerchantPayload(body, { creating = false } = {}) {
  const errors = [];
  if (!isPlainObject(body)) return { valid: false, errors: [{ field: 'body', message: 'Payload merchant tidak valid.' }] };
  if (creating && (typeof body.name !== 'string' || body.name.trim().length < 2 || body.name.trim().length > 160)) errors.push({ field: 'name', message: 'Nama merchant wajib 2 sampai 160 karakter.' });
  if (body.isActive !== undefined && typeof body.isActive !== 'boolean') errors.push({ field: 'isActive', message: 'isActive harus boolean.' });
  const hasLatitude = body.latitude !== undefined;
  const hasLongitude = body.longitude !== undefined;
  if (hasLatitude !== hasLongitude) errors.push({ field: 'latitude', message: 'Latitude dan longitude harus diisi bersamaan.' });
  if (hasLatitude && (typeof body.latitude !== 'number' || !Number.isFinite(body.latitude) || body.latitude < -90 || body.latitude > 90)) errors.push({ field: 'latitude', message: 'Latitude harus berada pada rentang -90..90.' });
  if (hasLongitude && (typeof body.longitude !== 'number' || !Number.isFinite(body.longitude) || body.longitude < -180 || body.longitude > 180)) errors.push({ field: 'longitude', message: 'Longitude harus berada pada rentang -180..180.' });
  if (!creating && body.isActive === undefined && !hasLatitude) errors.push({ field: 'body', message: 'Atur status merchant atau koordinat lokasi.' });
  return errors.length ? { valid: false, errors } : { valid: true, value: body };
}

function validatePromotionPayload(body, { creating = false } = {}) {
  const errors = [];
  if (creating || body?.code !== undefined) if (typeof body?.code !== 'string' || !/^[A-Za-z0-9_-]{3,40}$/.test(body.code.trim())) errors.push({ field: 'code', message: 'Kode promo 3 sampai 40 karakter alfanumerik.' });
  if (creating || body?.title !== undefined) if (typeof body?.title !== 'string' || body.title.trim().length < 2 || body.title.trim().length > 160) errors.push({ field: 'title', message: 'Judul promo wajib 2 sampai 160 karakter.' });
  if (creating || body?.terms !== undefined) if (typeof body?.terms !== 'string' || !body.terms.trim()) errors.push({ field: 'terms', message: 'Syarat promo wajib diisi.' });
  if (creating || body?.discountType !== undefined) if (!['DISCOUNT', 'FIXED', 'PERCENT'].includes(body?.discountType)) errors.push({ field: 'discountType', message: 'Jenis diskon harus DISCOUNT atau PERCENT.' });
  if (creating || body?.discountValue !== undefined) {
    const ceiling = body?.discountType === 'PERCENT' ? 100 : 20000;
    if (typeof body?.discountValue !== 'number' || !Number.isFinite(body.discountValue) || body.discountValue <= 0 || body.discountValue > ceiling) errors.push({ field: 'discountValue', message: `Nilai diskon harus lebih dari 0 dan maksimal ${ceiling}.` });
  }
  if (body?.minimumOrder !== undefined && (typeof body.minimumOrder !== 'number' || !Number.isFinite(body.minimumOrder) || body.minimumOrder < 0)) errors.push({ field: 'minimumOrder', message: 'Minimum transaksi harus angka nol atau lebih.' });
  if (body?.usageLimit !== undefined && body.usageLimit !== null && (!Number.isInteger(body.usageLimit) || body.usageLimit < 0)) errors.push({ field: 'usageLimit', message: 'Batas penggunaan harus bilangan bulat nol atau lebih; null berarti tanpa batas.' });
  if (creating || body?.serviceCodes !== undefined) if (!Array.isArray(body?.serviceCodes) || body.serviceCodes.length === 0 || body.serviceCodes.some((service) => !['OJEK', 'MOBIL', 'FOOD', 'DELIVERY'].includes(service)) || new Set(body.serviceCodes).size !== body.serviceCodes.length) errors.push({ field: 'serviceCodes', message: 'Pilih minimal satu layanan yang valid tanpa duplikasi.' });
  for (const field of ['startsAt', 'endsAt']) if (body?.[field] != null && (typeof body[field] !== 'string' || Number.isNaN(Date.parse(body[field])))) errors.push({ field, message: `Tanggal ${field} tidak valid.` });
  if (body?.startsAt && body?.endsAt && Date.parse(body.startsAt) >= Date.parse(body.endsAt)) errors.push({ field: 'endsAt', message: 'Tanggal selesai harus setelah tanggal mulai.' });
  if (body?.isActive !== undefined && typeof body.isActive !== 'boolean') errors.push({ field: 'isActive', message: 'isActive harus boolean.' });
  return errors.length ? { valid: false, errors } : { valid: true, value: body };
}

export function createAdminRouter({ authenticate, db, storage }) {
  const router = Router();
  const live = db?.isEnabled?.() === true;
  const handle = createDbHandler(db);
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
      query: validatePaginationAndSort({ allowedStatuses: [] }),
    }),
    live
      ? handle(getAdminDashboard)
      : createTbdFeatureHandler({ gateId: 'TD-29, TD-16', featureName: 'ringkasan dashboard admin' })
  );

  router.get(
    '/admin/decision-support',
    ...guardAdmin,
    requirePermission('admin.reports.read'),
    validateRequest({
      query: (query = {}) => {
        const errors = [];
        if (query.role !== undefined && !['driver', 'customer'].includes(query.role)) {
          errors.push({ field: 'role', message: 'role harus driver atau customer.' });
        }
        const dateRange = validatePaginationAndSort({ requireDateRange: true })(query);
        if (!dateRange.valid) errors.push(...dateRange.errors);
        return errors.length ? { valid: false, errors } : { valid: true, value: dateRange.value };
      },
    }),
    live
      ? handle(getAdminDecisionSupport)
      : createTbdFeatureHandler({ gateId: 'TD-29, TD-16, TD-21', featureName: 'SPK peringkat Driver dan Pelanggan' }),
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
    live
      ? handle(listOrders)
      : createTbdFeatureHandler({ gateId: 'TD-29, TD-16', featureName: 'daftar pesanan admin' })
  );

  router.get(
    '/admin/orders/:id',
    ...guardAdmin,
    requirePermission('admin.orders.read'),
    validateRequest({ params: validatePositiveIntParam('id') }),
    live ? handle(getAdminOrderDetail) : createTbdFeatureHandler({ gateId: 'TD-29, TD-16', featureName: 'detail pesanan admin' })
  );

  router.patch(
    '/admin/orders/:id/food-status',
    ...guardAdmin,
    requirePermission('admin.orders.manage'),
    validateRequest({
      params: validatePositiveIntParam('id'),
      body: (body) => {
        if (!isPlainObject(body) || !Number.isSafeInteger(body.version) || body.version < 0) {
          return { valid: false, errors: [{ field: 'version', message: 'Versi pesanan tidak valid.' }] };
        }
        return { valid: true, value: { version: body.version } };
      },
    }),
    live
      ? handle(advanceAdminFoodOrder)
      : createTbdFeatureHandler({ gateId: 'TD-29, CR001-TBD-11', featureName: 'pemrosesan pesanan Makanan oleh Admin' }),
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
    live ? handle(listAdminPayments) : createTbdFeatureHandler({ gateId: 'TD-29, TD-16', featureName: 'daftar pembayaran admin' })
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
    live ? handle(getAdminReports) : createTbdFeatureHandler({ gateId: 'TD-29, TD-16', featureName: 'laporan operasional admin' })
  );

  router.get(
    '/admin/users/:id',
    ...guardAdmin,
    requirePermission('admin.users.read'),
    validateRequest({ params: validatePositiveIntParam('id') }),
    live ? handle(getAdminUserDetail) : createTbdFeatureHandler({ gateId: 'TD-29, TD-16', featureName: 'detail pengguna admin' })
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
        if (query.search !== undefined && (typeof query.search !== 'string' || query.search.length > 120)) {
          return { valid: false, errors: [{ field: 'search', message: 'search maksimal 120 karakter.' }] };
        }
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
    live ? handle(listAdminUsers) : createTbdFeatureHandler({ gateId: 'TD-29, TD-16', featureName: 'daftar pengguna admin' })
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
    live ? handle(updateAdminUserStatus) : createTbdFeatureHandler({ gateId: 'TD-29, TD-16', featureName: 'perubahan status akun pengguna' })
  );

  router.get(
    '/admin/drivers',
    ...guardAdmin,
    requirePermission('admin.drivers.read'),
    validateRequest({
      query: (query = {}) => {
        const base = validatePaginationAndSort()(query);
        if (!base.valid) return base;
        if (query.search !== undefined && (typeof query.search !== 'string' || query.search.length > 120)) {
          return { valid: false, errors: [{ field: 'search', message: 'search maksimal 120 karakter.' }] };
        }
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
    live ? handle(listAdminDrivers) : createTbdFeatureHandler({ gateId: 'TD-29, TD-16', featureName: 'daftar profil driver admin' })
  );

  router.get(
    '/admin/driver-verifications',
    ...guardAdmin,
    requirePermission('admin.driver_verification.read'),
    validateRequest({
      query: (query = {}) => {
        const base = validatePaginationAndSort({ allowedStatuses: DRIVER_VERIFICATION_STATUSES })(query);
        if (!base.valid) return base;
        if (query.search !== undefined && (typeof query.search !== 'string' || query.search.length > 120)) {
          return { valid: false, errors: [{ field: 'search', message: 'Pencarian maksimal 120 karakter.' }] };
        }
        return base;
      },
    }),
    live ? handle(listAdminDriverVerifications) : createTbdFeatureHandler({ gateId: 'TD-29, TD-16', featureName: 'antrean verifikasi driver' })
  );

  router.get(
    '/admin/driver-verifications/:id',
    ...guardAdmin,
    requirePermission('admin.driver_verification.read'),
    validateRequest({ params: validatePositiveIntParam('id') }),
    live ? async (req, res, next) => {
      try {
        const result = await getAdminDriverDetail({ db, req, storage });
        res.json({ data: result?.data ?? null, meta: { requestId: req.requestId, ...(result?.meta ?? {}) } });
      } catch (error) { next(error); }
    } : createTbdFeatureHandler({ gateId: 'TD-29, TD-16', featureName: 'detail verifikasi driver' })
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
    async (req, res, next) => {
      try {
        const [rows] = await db.query(
          `SELECT storage_ref FROM driver_documents WHERE id = $1 AND driver_id = $2 LIMIT 1`,
          [req.params.docId, req.params.id]
        );
        if (!rows[0]?.storage_ref) {
          res.status(404).json({ error: { code: 'DOCUMENT_FILE_NOT_FOUND', message: 'Berkas dokumen tidak ditemukan.' }, requestId: req.requestId });
          return;
        }
        const file = await storage.openPrivateStream(rows[0].storage_ref);
        const extension = file.mimeType === 'application/pdf' ? 'pdf' : file.mimeType === 'image/png' ? 'png' : 'jpg';
        res.set({
          'Content-Type': file.mimeType,
          'Content-Length': String(file.size),
          'Content-Disposition': `inline; filename="dokumen-driver.${extension}"`,
          'Cache-Control': 'private, no-store',
          'X-Content-Type-Options': 'nosniff',
        });
        file.stream.on('error', next);
        file.stream.pipe(res);
      } catch (error) { next(error); }
    }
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
    live ? async (req, res, next) => {
      try {
        const result = await decideAdminDriverVerification({ db, req, storage });
        res.status(result?.status ?? 200).json({ data: result?.data ?? null, meta: { requestId: req.requestId } });
      } catch (error) { next(error); }
    } : createTbdFeatureHandler({ gateId: 'TD-29, TD-36, TD-16', featureName: 'keputusan verifikasi driver' })
  );

  router.get(
    '/admin/services',
    ...guardAdmin,
    requirePermission('admin.services.manage'),
    live ? handle(getAdminServices) : createTbdFeatureHandler({ gateId: 'TD-29, TD-16', featureName: 'daftar layanan dan tarif admin' })
  );

  router.get(
    '/admin/notifications',
    ...guardAdmin,
    requirePermission('admin.notifications.read'),
    validateRequest({ query: validatePaginationAndSort() }),
    live ? handle(listAdminNotifications) : createTbdFeatureHandler({ gateId: 'TD-18, TD-16', featureName: 'notifikasi admin' })
  );

  router.get(
    '/admin/payment-provider-events',
    ...guardAdmin,
    requirePermission('admin.payments.read'),
    validateRequest({ query: (query = {}) => {
      const errors = [];
      const page = query.page === undefined ? 1 : Number(query.page);
      const limit = query.limit === undefined ? 20 : Number(query.limit);
      if (!Number.isInteger(page) || page < 1) errors.push({ field: 'page', message: 'page harus integer positif.' });
      if (!Number.isInteger(limit) || limit < 1 || limit > 100) errors.push({ field: 'limit', message: 'limit harus integer 1 sampai 100.' });
      if (query.status !== undefined && !['RECEIVED', 'APPLIED', 'REPLAYED', 'REJECTED'].includes(query.status)) errors.push({ field: 'status', message: 'Status ledger tidak valid.' });
      return errors.length ? { valid: false, errors } : { valid: true, value: { page, limit, status: query.status } };
    } }),
    live ? handle(listPaymentProviderEvents) : createTbdFeatureHandler({ gateId: 'TD-16, TD-29, TD-34', featureName: 'ledger event pembayaran provider' })
  );

  router.get('/admin/merchants', ...guardAdmin, requirePermission('admin.merchants.read'), live ? handle(listAdminMerchants) : createTbdFeatureHandler({ gateId: 'TD-29, TD-16', featureName: 'daftar merchant' }));
  router.post('/admin/merchants', ...guardAdmin, requirePermission('admin.merchants.manage'), validateRequest({ body: (body) => validateMerchantPayload(body, { creating: true }) }), live ? handle(createAdminMerchant) : createTbdFeatureHandler({ gateId: 'TD-29, TD-16', featureName: 'pembuatan merchant' }));
  router.patch('/admin/merchants/:id', ...guardAdmin, requirePermission('admin.merchants.manage'), validateRequest({ params: validatePositiveIntParam('id'), body: validateMerchantPayload }), live ? handle(updateAdminMerchant) : createTbdFeatureHandler({ gateId: 'TD-29, TD-16', featureName: 'perubahan status merchant' }));

  router.get('/admin/menus', ...guardAdmin, requirePermission('admin.menus.read'), validateRequest({ query: (query = {}) => { if (query.merchantId !== undefined && !/^[1-9]\\d*$/.test(query.merchantId)) return { valid: false, errors: [{ field: 'merchantId', message: 'merchantId harus integer positif.' }] }; return { valid: true, value: { ...query } }; } }), live ? handle(listAdminMenus) : createTbdFeatureHandler({ gateId: 'TD-29, TD-16', featureName: 'daftar menu merchant' }));
  router.post('/admin/menus', ...guardAdmin, requirePermission('admin.menus.manage'), validateRequest({ body: (body) => { const errors = []; if (typeof body?.merchantId !== 'string' || !/^[1-9]\\d*$/.test(body.merchantId)) errors.push({ field: 'merchantId', message: 'merchantId harus integer positif.' }); if (typeof body?.name !== 'string' || body.name.trim().length < 2 || body.name.trim().length > 160) errors.push({ field: 'name', message: 'Nama menu wajib 2 sampai 160 karakter.' }); if (body?.price !== undefined && (typeof body.price !== 'number' || !Number.isFinite(body.price) || body.price < 0)) errors.push({ field: 'price', message: 'Harga harus angka >= 0.' }); if (body?.isAvailable !== undefined && typeof body.isAvailable !== 'boolean') errors.push({ field: 'isAvailable', message: 'isAvailable harus boolean.' }); return errors.length ? { valid: false, errors } : { valid: true, value: body }; } }), live ? handle(createAdminMenu) : createTbdFeatureHandler({ gateId: 'TD-29, TD-16', featureName: 'pembuatan item menu' }));
  router.patch('/admin/menus/:id', ...guardAdmin, requirePermission('admin.menus.manage'), validateRequest({ params: validatePositiveIntParam('id'), body: (body) => { const errors = []; if (body?.isAvailable !== undefined && typeof body.isAvailable !== 'boolean') errors.push({ field: 'isAvailable', message: 'isAvailable harus boolean.' }); if (body?.price !== undefined && (typeof body.price !== 'number' || !Number.isFinite(body.price) || body.price < 0)) errors.push({ field: 'price', message: 'Harga harus angka >= 0.' }); return errors.length ? { valid: false, errors } : { valid: true, value: body }; } }), live ? handle(updateAdminMenu) : createTbdFeatureHandler({ gateId: 'TD-29, TD-16', featureName: 'pembaruan item menu' }));

  router.get('/admin/promotions', ...guardAdmin, requirePermission('admin.promotions.manage'), live ? handle(listAdminPromotions) : createTbdFeatureHandler({ gateId: 'TD-29, TD-16', featureName: 'daftar promo' }));
  router.post('/admin/promotions', ...guardAdmin, requirePermission('admin.promotions.manage'), validateRequest({ body: (body) => validatePromotionPayload(body, { creating: true }) }), live ? handle(createAdminPromotion) : createTbdFeatureHandler({ gateId: 'TD-29, TD-16', featureName: 'pembuatan promo' }));
  router.patch('/admin/promotions/:id', ...guardAdmin, requirePermission('admin.promotions.manage'), validateRequest({ params: validatePositiveIntParam('id'), body: validatePromotionPayload }), live ? handle(updateAdminPromotion) : createTbdFeatureHandler({ gateId: 'TD-29, TD-16', featureName: 'pembaruan promo' }));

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
