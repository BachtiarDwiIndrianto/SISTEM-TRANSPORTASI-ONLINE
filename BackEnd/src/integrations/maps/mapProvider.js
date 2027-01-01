import { AppError } from '../../middlewares/errorHandler.js';
import { getRouteDistanceMeters } from '../../services/osrmRouteService.js';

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

export function createOsrmMapProvider({ config }) {
  const descriptor = Object.freeze({
    name: 'maps',
    provider: 'osrm',
    active: true,
    isStub: false,
    capabilities: ['route'],
    gate: 'TD-07',
    statusLabel: 'OSRM aktif untuk perhitungan rute',
  });

  return Object.freeze({
    getDescriptor: () => descriptor,
    estimateRoute: ({ pickup, dropoff }) =>
      getRouteDistanceMeters({ config, pickup, dropoff }),
    geocodeAddress: async () => {
      throw new AppError(
        501,
        'GEOCODING_NOT_AVAILABLE',
        'Pencarian alamat tersedia melalui layanan tempat, bukan OSRM.',
      );
    },
  });
}
