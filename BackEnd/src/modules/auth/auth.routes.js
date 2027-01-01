import { Router } from 'express';
import { CLIENT_TYPES, ROLES } from '../../config/constants.js';
import { AppError } from '../../middlewares/errorHandler.js';
import { createTbdFeatureHandler } from '../../middlewares/gatedFeature.js';
import { createRateLimiter } from '../../middlewares/rateLimiter.js';
import { validateRequest } from '../../middlewares/validate.js';
import { isPlainObject, isValidEmail, isValidPhone } from '../../utils/validators.js';
import {
  confirmPasswordReset,
  createSession,
  refreshSession,
  registerUser,
  requestPasswordReset,
  resendOtp,
  revokeSession,
  verifyOtp,
} from '../../services/authService.js';

const CLIENT_TYPE_LIST = Object.values(CLIENT_TYPES);

export function createAuthRouter({ config, authenticate, db, otpProvider }) {
  const router = Router();
  const live = db?.isEnabled?.() === true;
  const authRateLimiter = createRateLimiter({
    windowMs: config.rateLimit.windowMs,
    maxRequests: config.rateLimit.authMaxRequests,
  });
  const liveHandler = (handler, { successStatus = 200 } = {}) => async (req, res, next) => {
    try {
      const result = await handler({ db, config, req });
      const { status, ...payload } = result ?? {};
      const httpStatus = typeof status === 'number' ? status : successStatus;
      res.status(httpStatus).json({ ...payload, meta: { requestId: req.requestId } });
    } catch (error) {
      next(error);
    }
  };

  router.post(
    '/auth/registrations',
    authRateLimiter,
    validateRequest({
      body: (body) => {
        if (!isPlainObject(body)) {
          return { valid: false, errors: [{ field: 'body', message: 'Payload registrasi wajib berupa objek JSON.' }] };
        }
        const errors = [];
        if (typeof body.name !== 'string' || body.name.trim().length < 2 || body.name.trim().length > 120) {
          errors.push({ field: 'name', message: 'Nama wajib diisi (2-120 karakter).' });
        }
        if (body.phone !== undefined && !isValidPhone(body.phone)) {
          errors.push({ field: 'phone', message: 'Format nomor HP tidak valid.' });
        }
        if (body.email !== undefined && !isValidEmail(body.email)) {
          errors.push({ field: 'email', message: 'Format email tidak valid.' });
        }
        if (body.phone === undefined && body.email === undefined) {
          errors.push({ field: 'phone', message: 'Minimal phone atau email harus disertakan.' });
        }
        if (body.gender !== undefined && body.gender !== 'L' && body.gender !== 'P') {
          errors.push({ field: 'gender', message: 'gender harus L atau P.' });
        }
        if (typeof body.role !== 'string') {
          errors.push({ field: 'role', message: 'role wajib diisi.' });
        } else if (
          body.role !== ROLES.CUSTOMER &&
          body.role !== ROLES.DRIVER &&
          body.role !== ROLES.ADMIN &&
          body.role !== ROLES.MANAGER
        ) {
          errors.push({ field: 'role', message: 'Peran harus customer atau driver.' });
        }
        if (body.password !== undefined && (typeof body.password !== 'string' || !body.password.trim())) {
          errors.push({ field: 'password', message: 'password tidak boleh kosong.' });
        }
        return errors.length > 0 ? { valid: false, errors } : { valid: true, value: body };
      },
    }),
    (req, res, next) => {
      // Public signup is strictly restricted to customer and driver.
      if (req.body.role !== ROLES.CUSTOMER && req.body.role !== ROLES.DRIVER) {
        next(
          new AppError(
            403,
            'ROLE_SIGNUP_FORBIDDEN',
            'Pendaftaran publik hanya diperbolehkan untuk peran customer atau driver.'
          )
        );
        return;
      }
      next();
    },
    live
      ? liveHandler(({ db, config, req }) => registerUser({ db, config, otpProvider, body: req.body }), { successStatus: 201 })
      : createTbdFeatureHandler({ gateId: 'TD-08, TD-16, TD-17', featureName: 'registrasi akun & OTP' })
  );

  router.post(
    '/auth/otp/verify',
    authRateLimiter,
    validateRequest({
      body: (body) => {
        if (!isPlainObject(body)) {
          return { valid: false, errors: [{ field: 'body', message: 'Payload tidak valid.' }] };
        }
        const errors = [];
        if (typeof body.challengeId !== 'string' || !body.challengeId.trim()) {
          errors.push({ field: 'challengeId', message: 'challengeId wajib diisi.' });
        }
        if (typeof body.code !== 'string' || !/^\d{4,8}$/.test(body.code.trim())) {
          errors.push({ field: 'code', message: 'Kode OTP harus berupa 4-8 digit angka.' });
        }
        return errors.length > 0 ? { valid: false, errors } : { valid: true, value: body };
      },
    }),
    live
      ? liveHandler(({ db, req }) =>
          verifyOtp({ db, challengeId: req.body.challengeId, code: req.body.code.trim() })
        )
      : createTbdFeatureHandler({ gateId: 'TD-08, TD-16', featureName: 'verifikasi OTP' })
  );

  router.post(
    '/auth/otp/resend',
    authRateLimiter,
    validateRequest({
      body: (body) => {
        if (!isPlainObject(body) || typeof body.challengeId !== 'string' || !body.challengeId.trim()) {
          return { valid: false, errors: [{ field: 'challengeId', message: 'challengeId wajib diisi.' }] };
        }
        return { valid: true, value: body };
      },
    }),
    live
      ? liveHandler(({ db, config, req }) =>
          resendOtp({ db, config, otpProvider, challengeId: req.body.challengeId })
        )
      : createTbdFeatureHandler({ gateId: 'TD-08, TD-16', featureName: 'kirim ulang OTP' })
  );

  router.post(
    '/auth/sessions',
    authRateLimiter,
    validateRequest({
      body: (body) => {
        if (!isPlainObject(body)) {
          return { valid: false, errors: [{ field: 'body', message: 'Payload login tidak valid.' }] };
        }
        const errors = [];
        if (body.clientType !== undefined && !CLIENT_TYPE_LIST.includes(body.clientType)) {
          errors.push({ field: 'clientType', message: 'clientType tidak valid.' });
        }
        const hasIdentity =
          (typeof body.identity === 'string' && body.identity.trim().length > 0) ||
          isValidPhone(body.phone) ||
          isValidEmail(body.email);
        if (!hasIdentity) {
          errors.push({ field: 'identity', message: 'Identitas login wajib diisi.' });
        }
        if (body.password !== undefined && (typeof body.password !== 'string' || !body.password.trim())) {
          errors.push({ field: 'password', message: 'password tidak boleh kosong.' });
        }
        if (body.deviceInfo !== undefined && (typeof body.deviceInfo !== 'string' || body.deviceInfo.length > 200)) {
          errors.push({ field: 'deviceInfo', message: 'deviceInfo harus string <= 200 karakter.' });
        }
        return errors.length > 0 ? { valid: false, errors } : { valid: true, value: body };
      },
    }),
    live
      ? liveHandler(({ db, config, req }) => createSession({ db, config, body: req.body }))
      : createTbdFeatureHandler({ gateId: 'TD-08, TD-09, TD-16', featureName: 'autentikasi sesi' })
  );

  router.post(
    '/auth/sessions/refresh',
    authRateLimiter,
    validateRequest({
      body: (body) => {
        if (!isPlainObject(body) || typeof body.refreshToken !== 'string' || !body.refreshToken.trim()) {
          return { valid: false, errors: [{ field: 'refreshToken', message: 'refreshToken wajib diisi.' }] };
        }
        return { valid: true, value: body };
      },
    }),
    live
      ? liveHandler(({ db, config, req }) =>
          refreshSession({ db, config, refreshToken: req.body.refreshToken.trim() })
        )
      : createTbdFeatureHandler({ gateId: 'TD-09, TD-16', featureName: 'refresh token rotation' })
  );

  router.post(
    '/auth/password-reset/requests',
    authRateLimiter,
    validateRequest({
      body: (body) => {
        if (!isPlainObject(body)) {
          return { valid: false, errors: [{ field: 'body', message: 'Payload tidak valid.' }] };
        }
        const hasTarget =
          (typeof body.identity === 'string' && body.identity.trim().length > 0) ||
          isValidPhone(body.phone) ||
          isValidEmail(body.email);
        if (!hasTarget) {
          return { valid: false, errors: [{ field: 'identity', message: 'Identitas akun wajib diisi.' }] };
        }
        return { valid: true, value: body };
      },
    }),
    live
      ? liveHandler(({ db, config, req }) => requestPasswordReset({ db, config, otpProvider, body: req.body }))
      : createTbdFeatureHandler({ gateId: 'TD-08, TD-09', featureName: 'permintaan reset kata sandi' })
  );

  router.post(
    '/auth/password-reset/confirmations',
    authRateLimiter,
    validateRequest({
      body: (body) => {
        if (!isPlainObject(body)) {
          return { valid: false, errors: [{ field: 'body', message: 'Payload tidak valid.' }] };
        }
        const errors = [];
        if (typeof body.challengeId !== 'string' || !body.challengeId.trim()) {
          errors.push({ field: 'challengeId', message: 'challengeId wajib diisi.' });
        }
        if (typeof body.code !== 'string' || !/^\d{4,8}$/.test(body.code.trim())) {
          errors.push({ field: 'code', message: 'Kode OTP harus berupa 4-8 digit angka.' });
        }
        if (typeof body.newPassword !== 'string' || body.newPassword.length < 8) {
          errors.push({ field: 'newPassword', message: 'Kata sandi baru minimal 8 karakter.' });
        }
        return errors.length > 0 ? { valid: false, errors } : { valid: true, value: body };
      },
    }),
    live
      ? liveHandler(({ db, req }) =>
          confirmPasswordReset({
            db,
            challengeId: req.body.challengeId,
            code: req.body.code.trim(),
            newPassword: req.body.newPassword,
          })
        )
      : createTbdFeatureHandler({ gateId: 'TD-08, TD-09', featureName: 'konfirmasi reset kata sandi' })
  );

  router.delete(
    '/auth/sessions/current',
    authenticate,
    live
      ? liveHandler(({ db, req }) => revokeSession({ db, sessionId: req.auth.sessionId }))
      : createTbdFeatureHandler({ gateId: 'TD-09, TD-16', featureName: 'pencabutan sesi aktif' })
  );

  return router;
}
