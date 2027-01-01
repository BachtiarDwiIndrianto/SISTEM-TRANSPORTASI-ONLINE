import { AppError } from '../middlewares/errorHandler.js';

const PHOTON_ENDPOINT = 'https://photon.komoot.io/api/';
const CACHE_TTL_MS = 5 * 60_000;
const CACHE_LIMIT = 200;
const RESULT_LIMIT = 8;
const EARTH_RADIUS_METERS = 6_371_000;
const cache = new Map();

/** Calculates great-circle distance in meters between two WGS84 coordinates. */
export function haversineMeters(lat1, lon1, lat2, lon2) {
  const toRad = (deg) => (deg * Math.PI) / 180;
  const dLat = toRad(lat2 - lat1);
  const dLon = toRad(lon2 - lon1);
  const a =
    Math.sin(dLat / 2) ** 2 +
    Math.cos(toRad(lat1)) * Math.cos(toRad(lat2)) * Math.sin(dLon / 2) ** 2;
  return 2 * EARTH_RADIUS_METERS * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
}

function isIndonesiaFeature(properties, lat, lon) {
  const cc = typeof properties?.countrycode === 'string' ? properties.countrycode.trim().toUpperCase() : '';
  if (cc) return cc === 'ID';
  return lat >= -11.5 && lat <= 6.5 && lon >= 94.5 && lon <= 141.5;
}

function formatPlaceParts(properties) {
  const rawParts = [
    properties.name,
    properties.street,
    properties.housenumber,
    properties.district,
    properties.city,
    properties.county,
    properties.state,
  ];
  const uniqueParts = [];
  for (const part of rawParts) {
    if (typeof part !== 'string') continue;
    const trimmed = part.trim();
    if (!trimmed) continue;
    if (!uniqueParts.some((existing) => existing.toLowerCase() === trimmed.toLowerCase())) {
      uniqueParts.push(trimmed);
    }
  }
  if (uniqueParts.length === 0) return null;
  const [name, ...rest] = uniqueParts;
  return {
    name,
    subtitle: rest.join(', '),
    address: uniqueParts.join(', '),
  };
}

function deduplicatePlaces(places) {
  const kept = [];
  for (const candidate of places) {
    const addrKey = candidate.address.toLowerCase();
    const nameKey = candidate.name.toLowerCase();
    const isDuplicate = kept.some((existing) => {
      if (existing.address.toLowerCase() === addrKey) return true;
      if (existing.name.toLowerCase() !== nameKey) return false;
      return (
        haversineMeters(
          existing.latitude,
          existing.longitude,
          candidate.latitude,
          candidate.longitude,
        ) < 50
      );
    });
    if (!isDuplicate) kept.push(candidate);
  }
  return kept;
}

export function clearPlaceSearchCache() {
  cache.clear();
}

export async function searchPlaces({ query, latitude, longitude, fetchImpl = fetch }) {
  const normalizedQuery = query.trim().replace(/\s+/g, ' ');
  const hasOrigin = Number.isFinite(latitude) && Number.isFinite(longitude);
  const useCache = fetchImpl === fetch;
  const cacheKey = `${normalizedQuery.toLocaleLowerCase('id-ID')}|${
    hasOrigin ? `${latitude.toFixed(3)}|${longitude.toFixed(3)}` : ''
  }`;
  if (useCache) {
    const cached = cache.get(cacheKey);
    if (cached && cached.expiresAt > Date.now()) return cached.places;
  }

  const url = new URL(PHOTON_ENDPOINT);
  url.searchParams.set('q', normalizedQuery);
  // Photon supports default, de, en, fr (lang=id returns HTTP 400).
  url.searchParams.set('lang', 'default');
  url.searchParams.set('limit', '15');
  if (hasOrigin) {
    url.searchParams.set('lat', String(latitude));
    url.searchParams.set('lon', String(longitude));
    url.searchParams.set('zoom', '14');
    url.searchParams.set('location_bias_scale', '0.5');
  }

  const controller = new AbortController();
  const timeout = setTimeout(() => controller.abort(), 7_000);
  try {
    const response = await fetchImpl(url, {
      signal: controller.signal,
      headers: { 'User-Agent': 'SistemTransportasiOnline/1.0' },
    });
    if (!response.ok) {
      throw new AppError(502, 'PLACE_SEARCH_PROVIDER_ERROR', 'Pencarian alamat belum dapat digunakan. Coba lagi sebentar.');
    }
    const result = await response.json();
    const rawFeatures = Array.isArray(result?.features) ? result.features : [];
    const parsed = rawFeatures
      .map((feature) => {
        const properties = feature?.properties;
        const coordinates = feature?.geometry?.coordinates;
        const parts = properties && formatPlaceParts(properties);
        const longitudeValue = Number(coordinates?.[0]);
        const latitudeValue = Number(coordinates?.[1]);
        if (!parts || !Number.isFinite(latitudeValue) || !Number.isFinite(longitudeValue)) return null;
        const distanceMeters = hasOrigin
          ? Math.round(haversineMeters(latitude, longitude, latitudeValue, longitudeValue))
          : null;
        return {
          inIndonesia: isIndonesiaFeature(properties, latitudeValue, longitudeValue),
          place: {
            name: parts.name,
            subtitle: parts.subtitle,
            address: parts.address,
            latitude: latitudeValue,
            longitude: longitudeValue,
            ...(distanceMeters !== null ? { distanceMeters } : {}),
          },
        };
      })
      .filter(Boolean);

    const indonesiaMatches = parsed.filter((entry) => entry.inIndonesia);
    const scoped = (indonesiaMatches.length > 0 ? indonesiaMatches : parsed).map((entry) => entry.place);

    if (hasOrigin) {
      scoped.sort((a, b) => (a.distanceMeters ?? Infinity) - (b.distanceMeters ?? Infinity));
    }

    const places = deduplicatePlaces(scoped).slice(0, RESULT_LIMIT);

    if (useCache) {
      if (cache.size >= CACHE_LIMIT) cache.delete(cache.keys().next().value);
      cache.set(cacheKey, { places, expiresAt: Date.now() + CACHE_TTL_MS });
    }
    return places;
  } catch (error) {
    if (error instanceof AppError) throw error;
    throw new AppError(502, 'PLACE_SEARCH_UNAVAILABLE', 'Layanan pencarian alamat tidak dapat dihubungi. Coba lagi sebentar.');
  } finally {
    clearTimeout(timeout);
  }
}
