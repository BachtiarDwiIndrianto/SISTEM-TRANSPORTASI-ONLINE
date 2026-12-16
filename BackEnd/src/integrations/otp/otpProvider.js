import { AppError } from '../../middlewares/errorHandler.js';

export function createOtpProviderStub({ providerName = 'stub' } = {}) {
  const descriptor = Object.freeze({
    name: 'otp',
    provider: providerName,
    active: false,
    isStub: true,
    gate: 'TD-08',
    statusLabel: '[STUB/DEV ONLY - BELUM AKTIF, MENUNGGU TD-08]',
  });

  function assertNotActive() {
    throw new AppError(
      501,
      'INTEGRATION_NOT_ACTIVE',
      'Adapter OTP/SMS belum aktif dan menunggu keputusan TD-08.',
      [{ integration: 'otp', gate: 'TD-08', active: false }]
    );
  }

  return Object.freeze({
    getDescriptor: () => descriptor,
    sendOtp: async () => assertNotActive(),
  });
}
