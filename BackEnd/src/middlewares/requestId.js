import { randomUUID } from 'node:crypto';

// Restrict incoming correlation IDs to safe header/log characters to prevent header splitting and log injection.
const SAFE_REQUEST_ID_REGEX = /^[A-Za-z0-9._-]{1,128}$/;

export function requestIdMiddleware(req, res, next) {
  const incoming = req.get('X-Request-Id');
  const trimmed = typeof incoming === 'string' ? incoming.trim() : '';
  const requestId = SAFE_REQUEST_ID_REGEX.test(trimmed) ? trimmed : randomUUID();
  req.requestId = requestId;
  res.setHeader('X-Request-Id', requestId);
  next();
}
