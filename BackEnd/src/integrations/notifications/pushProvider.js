import { AppError } from '../../middlewares/errorHandler.js';

export function createPushProviderStub({ providerName = 'stub' } = {}) {
  const descriptor = Object.freeze({
    name: 'notifications',
    provider: providerName,
    active: false,
    isStub: true,
    gate: 'TD-18',
    statusLabel: '[STUB/DEV ONLY - BELUM AKTIF, MENUNGGU TD-18]',
  });

  function assertNotActive() {
    throw new AppError(
      501,
      'INTEGRATION_NOT_ACTIVE',
      'Adapter push notifikasi belum aktif dan menunggu keputusan TD-18.',
      [{ integration: 'notifications', gate: 'TD-18', active: false }]
    );
  }

  return Object.freeze({
    getDescriptor: () => descriptor,
    sendPush: async () => assertNotActive(),
  });
}
