import { AppError } from './errorHandler.js';
import { ROLES } from '../config/constants.js';

export function requireRole(...allowedRoles) {
  const roleSet = new Set(allowedRoles);
  return function roleGuard(req, _res, next) {
    if (!req.auth || !roleSet.has(req.auth.role)) {
      next(
        new AppError(
          403,
          'FORBIDDEN',
          'Peran pengguna tidak memiliki akses ke endpoint ini.'
        )
      );
      return;
    }
    next();
  };
}

export function requireClientType(...allowedClientTypes) {
  const clientSet = new Set(allowedClientTypes);
  return function clientTypeGuard(req, _res, next) {
    if (!req.auth || !clientSet.has(req.auth.clientType)) {
      next(
        new AppError(
          403,
          'CLIENT_TYPE_FORBIDDEN',
          'Aplikasi klien tidak diizinkan mengakses resource ini.'
        )
      );
      return;
    }
    next();
  };
}

export function requireManagerReadOnly() {
  return function managerReadOnlyGuard(req, _res, next) {
    if (req.auth?.role !== ROLES.MANAGER) {
      next(
        new AppError(
          403,
          'FORBIDDEN',
          'Endpoint ini hanya dapat diakses oleh Manajer.'
        )
      );
      return;
    }
    if (req.method !== 'GET' && req.method !== 'HEAD') {
      next(
        new AppError(
          403,
          'MANAGER_READ_ONLY_FORBIDDEN',
          'Portal Manajer bersifat baca-saja (Read-Only) dan tidak mengizinkan perubahan data.'
        )
      );
      return;
    }
    next();
  };
}

// Default-deny granular permission check per TD-10 / TD-29 / TECHNICAL_PLAN §9.1.
export function requirePermission(permissionKey, { approvedPermissions } = {}) {
  return function permissionGuard(req, _res, next) {
    const runtimeRbac = req.app?.locals?.config?.rbac ?? {};
    const localApproved = runtimeRbac.allowLocalRbac
      ? new Set(runtimeRbac.approvedPermissions ?? [])
      : new Set();
    const approved = approvedPermissions instanceof Set
      ? approvedPermissions
      : approvedPermissions instanceof Array
        ? new Set(approvedPermissions)
        : localApproved;
    const tokenPermissions = new Set(req.auth?.permissions ?? []);
    const isApproved = approved.has(permissionKey) && tokenPermissions.has(permissionKey);
    if (!isApproved) {
      next(
        new AppError(
          403,
          'PERMISSION_DENIED',
          `Izin ${permissionKey} ditolak oleh kebijakan default-deny sebelum matriks hak akses TD-29 disahkan.`,
          [{ permission: permissionKey, gates: ['TD-10', 'TD-29'], approved: false }]
        )
      );
      return;
    }
    next();
  };
}

export function requireVerifiedDriver() {
  return function verifiedDriverGuard(req, _res, next) {
    if (req.auth?.role !== ROLES.DRIVER) {
      next(new AppError(403, 'FORBIDDEN', 'Hanya Driver yang dapat mengakses endpoint ini.'));
      return;
    }
    if (req.auth.driverVerificationStatus !== 'APPROVED') {
      next(
        new AppError(
          403,
          'DRIVER_NOT_APPROVED',
          'Akun driver belum disetujui untuk melakukan aktivitas operasional.'
        )
      );
      return;
    }
    next();
  };
}

export function requireIdempotencyKey() {
  return function idempotencyKeyGuard(req, _res, next) {
    const key = req.get('Idempotency-Key');
    if (!key || !key.trim()) {
      next(
        new AppError(
          400,
          'MISSING_IDEMPOTENCY_KEY',
          'Header Idempotency-Key wajib disertakan pada pembuatan pesanan.'
        )
      );
      return;
    }
    if (key.trim().length > 128) {
      next(
        new AppError(
          422,
          'VALIDATION_ERROR',
          'Header Idempotency-Key melebihi panjang maksimum.',
          [{ location: 'headers', field: 'Idempotency-Key', message: 'Maksimum 128 karakter.' }]
        )
      );
      return;
    }
    req.idempotencyKey = key.trim();
    next();
  };
}
