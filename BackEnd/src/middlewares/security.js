import cors from 'cors';
import helmet from 'helmet';
import { AppError } from './errorHandler.js';

export function createSecurityMiddleware(allowedOrigins) {
  const originSet = new Set(allowedOrigins);

  const corsMiddleware = cors({
    origin(origin, callback) {
      // Allow non-browser clients (curl, mobile apps, health probes) without Origin header.
      if (!origin || originSet.has(origin)) {
        callback(null, true);
        return;
      }
      callback(
        new AppError(403, 'CORS_ORIGIN_DENIED', 'Origin tidak diizinkan mengakses layanan ini.')
      );
    },
    methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
    allowedHeaders: [
      'Content-Type',
      'Authorization',
      'Idempotency-Key',
      'X-Request-Id',
      'X-Client-Type',
    ],
    exposedHeaders: ['X-Request-Id'],
    credentials: true,
  });

  return [
    helmet({
      contentSecurityPolicy: {
        directives: {
          defaultSrc: ["'none'"],
        },
      },
    }),
    corsMiddleware,
  ];
}
