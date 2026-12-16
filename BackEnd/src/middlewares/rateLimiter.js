import { AppError } from './errorHandler.js';

export function createRateLimiter({
  windowMs = 60_000,
  maxRequests = 100,
  maxBuckets = 10_000,
} = {}) {
  const buckets = new Map();

  function pruneExpiredBuckets(now) {
    for (const [key, entry] of buckets.entries()) {
      if (now >= entry.resetAt) {
        buckets.delete(key);
      }
    }
    // Evict oldest entries if bucket count still exceeds cap to prevent unbounded memory growth.
    while (buckets.size >= maxBuckets) {
      const oldestKey = buckets.keys().next().value;
      if (oldestKey === undefined) break;
      buckets.delete(oldestKey);
    }
  }

  return function rateLimiter(req, res, next) {
    const now = Date.now();
    const key = `${req.ip || 'unknown'}:${req.baseUrl || ''}${req.path || ''}`;
    const existing = buckets.get(key);

    if (!existing || now >= existing.resetAt) {
      if (buckets.size >= maxBuckets) {
        pruneExpiredBuckets(now);
      }
      buckets.set(key, { count: 1, resetAt: now + windowMs });
      res.setHeader('X-RateLimit-Limit', String(maxRequests));
      res.setHeader('X-RateLimit-Remaining', String(Math.max(0, maxRequests - 1)));
      next();
      return;
    }

    existing.count += 1;
    const remaining = Math.max(0, maxRequests - existing.count);
    res.setHeader('X-RateLimit-Limit', String(maxRequests));
    res.setHeader('X-RateLimit-Remaining', String(remaining));

    if (existing.count > maxRequests) {
      const retryAfterSeconds = Math.max(1, Math.ceil((existing.resetAt - now) / 1000));
      res.setHeader('Retry-After', String(retryAfterSeconds));
      next(
        new AppError(
          429,
          'RATE_LIMIT_EXCEEDED',
          'Terlalu banyak permintaan. Silakan coba beberapa saat lagi.'
        )
      );
      return;
    }

    next();
  };
}
