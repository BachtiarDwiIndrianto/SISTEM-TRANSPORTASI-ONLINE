import { Router } from 'express';
import { CLIENT_TYPES, ROLES } from '../../config/constants.js';
import { requireClientType, requireRole } from '../../middlewares/authorize.js';
import { createRateLimiter } from '../../middlewares/rateLimiter.js';
import { validateRequest } from '../../middlewares/validate.js';
import { searchPlaces } from '../../services/placeSearchService.js';

export function createPlacesRouter({ config, authenticate, searchPlacesFn = searchPlaces }) {
  const router = Router();
  const searchLimiter = createRateLimiter({
    windowMs: config.rateLimit.windowMs,
    maxRequests: Math.min(config.rateLimit.maxRequests, 60),
  });

  router.get(
    '/places/search',
    authenticate,
    requireClientType(CLIENT_TYPES.CUSTOMER_APP),
    requireRole(ROLES.CUSTOMER),
    searchLimiter,
    validateRequest({
      query: (query) => {
        const term = typeof query.q === 'string' ? query.q.trim() : '';
        const latitude = query.lat === undefined ? undefined : Number(query.lat);
        const longitude = query.lon === undefined ? undefined : Number(query.lon);
        const errors = [];
        if (term.length < 2 || term.length > 100) {
          errors.push({ field: 'q', message: 'Masukkan minimal 2 karakter (maksimal 100 karakter).' });
        }
        if (
          query.lat !== undefined &&
          (!Number.isFinite(latitude) || latitude < -90 || latitude > 90)
        ) {
          errors.push({ field: 'lat', message: 'Latitude tidak valid.' });
        }
        if (
          query.lon !== undefined &&
          (!Number.isFinite(longitude) || longitude < -180 || longitude > 180)
        ) {
          errors.push({ field: 'lon', message: 'Longitude tidak valid.' });
        }
        return errors.length > 0
          ? { valid: false, errors }
          : { valid: true, value: { q: term, lat: latitude, lon: longitude } };
      },
    }),
    async (req, res, next) => {
      try {
        const query = req.validated.query;
        const data = await searchPlacesFn({
          query: query.q,
          latitude: query.lat,
          longitude: query.lon,
        });
        res.json({ data, meta: { requestId: req.requestId, provider: 'photon' } });
      } catch (error) {
        next(error);
      }
    },
  );

  return router;
}
