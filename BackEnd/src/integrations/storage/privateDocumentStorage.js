import { AppError } from '../../middlewares/errorHandler.js';

export function createPrivateDocumentStorageStub({
  providerName = 'local_private',
  localStorageDir = './storage/private',
} = {}) {
  const descriptor = Object.freeze({
    name: 'storage',
    provider: providerName,
    localStorageDir,
    active: false,
    isStub: true,
    gate: 'TD-27',
    statusLabel: '[STUB/DEV ONLY - BELUM AKTIF, MENUNGGU TD-27]',
  });

  function assertNotActive() {
    throw new AppError(
      501,
      'INTEGRATION_NOT_ACTIVE',
      'Storage dokumen privat belum aktif dan menunggu keputusan TD-27.',
      [{ integration: 'storage', gate: 'TD-27', active: false }]
    );
  }

  return Object.freeze({
    getDescriptor: () => descriptor,
    savePrivateObject: async () => assertNotActive(),
    openPrivateStream: async () => assertNotActive(),
  });
}
