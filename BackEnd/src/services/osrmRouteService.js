import { AppError } from '../middlewares/errorHandler.js';

let nextRequestAt = 0;

async function waitForRateSlot() {
  const now = Date.now();
  const waitMs = Math.max(0, nextRequestAt - now);
  nextRequestAt = Math.max(now, nextRequestAt) + 1_000;
  if (waitMs > 0) await new Promise((resolve) => setTimeout(resolve, waitMs));
}

export async function getRouteDistanceMeters({ config, pickup, dropoff }) {
  const baseUrl = config?.integrations?.mapRoutingBaseUrl;
  if (config?.integrations?.mapProvider !== 'osrm' || !baseUrl) {
    throw new AppError(503, 'ROUTE_PROVIDER_NOT_CONFIGURED', 'Endpoint OSRM belum dikonfigurasi di backend.');
  }

  const coordinates = `${pickup.lng},${pickup.lat};${dropoff.lng},${dropoff.lat}`;
  const url = `${baseUrl}/route/v1/driving/${coordinates}?overview=full&geometries=polyline&steps=false`;
  await waitForRateSlot();
  const controller = new AbortController();
  const timeout = setTimeout(() => controller.abort(), 10_000);
  try {
    const response = await fetch(url, {
      signal: controller.signal,
      headers: { 'User-Agent': 'SistemTransportasiOnline/1.0' },
    });
    if (!response.ok) {
      throw new AppError(502, 'ROUTE_PROVIDER_ERROR', 'Layanan rute OpenStreetMap belum dapat menghitung perjalanan.');
    }
    const result = await response.json();
    const route = result?.routes?.[0];
    const distanceMeters = route?.distance;
    const durationSeconds = route?.duration;
    const encodedPolyline = route?.geometry;
    if (result?.code !== 'Ok' || !Number.isFinite(distanceMeters) || distanceMeters <= 0 || typeof encodedPolyline !== 'string') {
      throw new AppError(422, 'ROUTE_NOT_FOUND', 'Rute untuk titik yang dipilih tidak ditemukan.');
    }
    return { distanceMeters: Math.round(distanceMeters), durationSeconds: Number.isFinite(durationSeconds) ? Math.round(durationSeconds) : null, encodedPolyline, routeProvider: 'osrm' };
  } catch (error) {
    if (error instanceof AppError) throw error;
    throw new AppError(502, 'ROUTE_PROVIDER_UNAVAILABLE', 'Layanan rute OpenStreetMap tidak dapat dihubungi. Coba lagi sebentar.');
  } finally {
    clearTimeout(timeout);
  }
}
