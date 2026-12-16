import { AppError } from '../../middlewares/errorHandler.js';

export function createMapProviderStub({ providerName = 'stub' } = {}) {
  const descriptor = Object.freeze({
    name: 'maps',
    provider: providerName,
    active: false,
    isStub: true,
    gate: 'TD-07',
    statusLabel: '[STUB/DEV ONLY - BELUM AKTIF, MENUNGGU TD-07]',
  });

  function assertNotActive() {
    throw new AppError(
      501,
      'INTEGRATION_NOT_ACTIVE',
      'Adapter peta belum aktif dan menunggu keputusan TD-07.',
      [{ integration: 'maps', gate: 'TD-07', active: false }]
    );
  }

  return Object.freeze({
    getDescriptor: () => descriptor,
    estimateRoute: async () => assertNotActive(),
    geocodeAddress: async () => assertNotActive(),
  });
}
