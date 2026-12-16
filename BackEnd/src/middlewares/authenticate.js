import { AppError } from './errorHandler.js';
import { verifyHs256Jwt } from '../utils/jwt.js';
import { ROLE_CLIENT_TYPE_MAP } from '../config/constants.js';

export function createAuthenticateMiddleware({
  config,
  isSessionRevoked = async () => false,
} = {}) {
  const accessSecret = config?.auth?.accessSecret ?? '';
  const issuer = config?.auth?.issuer || undefined;
  const audience = config?.auth?.audience || undefined;

  return async function authenticate(req, _res, next) {
    const authHeader = req.get('Authorization');
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      next(
        new AppError(
          401,
          'UNAUTHORIZED',
          'Token autentikasi diperlukan untuk mengakses endpoint ini.'
        )
      );
      return;
    }

    const token = authHeader.slice('Bearer '.length).trim();
    if (!token) {
      next(
        new AppError(
          401,
          'UNAUTHORIZED',
          'Token autentikasi diperlukan untuk mengakses endpoint ini.'
        )
      );
      return;
    }

    if (!accessSecret) {
      next(
        new AppError(
          501,
          'AUTH_NOT_CONFIGURED',
          'Mekanisme sesi dan token autentikasi belum aktif sebelum keputusan TD-08 dan TD-09 disahkan.',
          [{ gates: ['TD-08', 'TD-09'], active: false }]
        )
      );
      return;
    }

    const verified = verifyHs256Jwt(token, accessSecret, { issuer, audience });
    if (!verified.valid) {
      const code = verified.reason === 'TOKEN_EXPIRED' ? 'TOKEN_EXPIRED' : 'TOKEN_INVALID';
      const message =
        code === 'TOKEN_EXPIRED'
          ? 'Sesi token telah kedaluwarsa. Silakan perbarui sesi atau masuk ulang.'
          : 'Token autentikasi tidak valid.';
      next(new AppError(401, code, message));
      return;
    }

    const { payload } = verified;
    const expectedClientType = ROLE_CLIENT_TYPE_MAP[payload.role];
    if (!payload.sub || !expectedClientType) {
      next(new AppError(401, 'TOKEN_INVALID', 'Klaim peran atau identitas token tidak valid.'));
      return;
    }

    if (typeof payload.sid !== 'string' || !payload.sid.trim()) {
      next(new AppError(401, 'TOKEN_INVALID', 'Klaim sesi (sid) pada token tidak valid.'));
      return;
    }

    if (typeof payload.clientType !== 'string' || payload.clientType !== expectedClientType) {
      next(
        new AppError(
          403,
          'CLIENT_TYPE_FORBIDDEN',
          'Token tidak diizinkan digunakan pada aplikasi klien ini.'
        )
      );
      return;
    }

    const headerClientType = req.get('X-Client-Type');
    if (headerClientType && headerClientType.trim() !== expectedClientType) {
      next(
        new AppError(
          403,
          'CLIENT_TYPE_FORBIDDEN',
          'Header X-Client-Type tidak sesuai dengan tipe aplikasi token.'
        )
      );
      return;
    }

    if (payload.accountStatus !== 'ACTIVE') {
      next(
        new AppError(
          403,
          'ACCOUNT_INACTIVE',
          'Akun belum aktif atau sedang dibatasi.'
        )
      );
      return;
    }

    const revoked = await isSessionRevoked(payload.sid);
    if (revoked) {
      next(
        new AppError(
          401,
          'SESSION_REVOKED',
          'Sesi Anda telah dicabut. Silakan masuk kembali.'
        )
      );
      return;
    }

    req.auth = Object.freeze({
      userId: String(payload.sub),
      role: payload.role,
      clientType: payload.clientType,
      sessionId: payload.sid,
      accountStatus: payload.accountStatus,
      driverId: payload.driverId ? String(payload.driverId) : null,
      driverVerificationStatus: payload.driverVerificationStatus || null,
      permissions: Array.isArray(payload.permissions) ? [...payload.permissions] : [],
    });

    next();
  };
}
