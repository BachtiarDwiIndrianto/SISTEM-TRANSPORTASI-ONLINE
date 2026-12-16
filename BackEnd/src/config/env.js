import 'dotenv/config';
import { isSecureJwtSecret } from '../utils/jwt.js';

const DEFAULT_ORIGINS = ['http://localhost:5173', 'http://localhost:5174'];
const VALID_NODE_ENVS = new Set(['development', 'test', 'production']);
const VALID_LOG_LEVELS = new Set(['error', 'warn', 'info', 'http', 'verbose', 'debug', 'silly']);

function parsePort(rawPort, fieldName = 'PORT') {
  if (rawPort === undefined || rawPort === '') return fieldName === 'PORT' ? 3000 : 3306;
  const port = Number(rawPort);
  if (!Number.isInteger(port) || port < 0 || port > 65535) {
    throw new Error(`Invalid ${fieldName} value.`);
  }
  return port;
}

function parsePositiveInt(rawValue, fallback, fieldName) {
  if (rawValue === undefined || rawValue === '') return fallback;
  const parsed = Number(rawValue);
  if (!Number.isInteger(parsed) || parsed <= 0) {
    throw new Error(`Invalid ${fieldName} value.`);
  }
  return parsed;
}

function parseBoolean(rawValue, fallback, fieldName) {
  if (rawValue === undefined || rawValue === '') return fallback;
  const normalized = String(rawValue).trim().toLowerCase();
  if (normalized === 'true' || normalized === '1') return true;
  if (normalized === 'false' || normalized === '0') return false;
  throw new Error(`Invalid boolean value for ${fieldName}.`);
}

function parseNodeEnv(rawValue) {
  const value = String(rawValue ?? 'development')
    .trim()
    .toLowerCase();
  if (!VALID_NODE_ENVS.has(value)) {
    throw new Error('Invalid NODE_ENV value. Allowed values: development, test, production.');
  }
  return value;
}

function parseLogLevel(rawValue) {
  const value = String(rawValue ?? 'info')
    .trim()
    .toLowerCase();
  if (!VALID_LOG_LEVELS.has(value)) {
    throw new Error(`Invalid LOG_LEVEL value. Allowed values: ${[...VALID_LOG_LEVELS].join(', ')}.`);
  }
  return value;
}

function parseApiPrefix(rawValue) {
  const value = String(rawValue ?? '/api/v1').trim();
  const normalized = value.startsWith('/') ? value : `/${value}`;
  if (!/^\/[A-Za-z0-9/_-]+$/.test(normalized) || normalized.endsWith('/')) {
    throw new Error('Invalid API_PREFIX value.');
  }
  return normalized;
}

function parseOrigins(rawOrigins) {
  if (!rawOrigins || rawOrigins.trim() === '') return DEFAULT_ORIGINS;

  const origins = rawOrigins
    .split(',')
    .map((item) => item.trim())
    .filter(Boolean);

  if (origins.length === 0) return DEFAULT_ORIGINS;

  for (const origin of origins) {
    if (origin === '*') {
      throw new Error('CORS_ALLOWED_ORIGINS must not contain a wildcard.');
    }
    let parsed;
    try {
      parsed = new URL(origin);
    } catch {
      throw new Error('Invalid CORS_ALLOWED_ORIGINS entry.');
    }
    if (!['http:', 'https:'].includes(parsed.protocol) || !parsed.hostname) {
      throw new Error('CORS_ALLOWED_ORIGINS entries must use http or https.');
    }
  }

  return origins;
}

function parseJwtSecret(rawSecret, fieldName) {
  if (rawSecret === undefined || rawSecret === '') return '';
  if (!isSecureJwtSecret(rawSecret)) {
    throw new Error(`${fieldName} must be at least 32 bytes and must not be a placeholder or repeated character.`);
  }
  return rawSecret;
}

function parseDatabaseEnabled(rawValue, source = {}) {
  const enabled = parseBoolean(rawValue, false, 'DB_ENABLED');
  if (enabled && String(source.ALLOW_DB_RUNTIME ?? '').trim().toLowerCase() !== 'true') {
    throw new Error(
      'DB_ENABLED=true is not allowed without ALLOW_DB_RUNTIME=true: runtime database requires explicit local authorization.'
    );
  }
  return enabled;
}

function parseStubProvider(rawValue, fieldName, fallback, allowed) {
  const value = String(rawValue ?? fallback).trim().toLowerCase();
  if (!allowed.includes(value)) {
    throw new Error(
      `${fieldName}="${value}" is not allowed: external providers require an approved TD gate. Allowed values: ${allowed.join(', ')}.`
    );
  }
  return value;
}

export function loadEnv(overrides = {}) {
  const source = { ...process.env, ...overrides };
  const nodeEnv = parseNodeEnv(source.NODE_ENV);
  const apiPrefix = parseApiPrefix(source.API_PREFIX);
  const accessSecret = parseJwtSecret(source.JWT_ACCESS_SECRET, 'JWT_ACCESS_SECRET');
  const refreshSecret = parseJwtSecret(source.JWT_REFRESH_SECRET, 'JWT_REFRESH_SECRET');

  if (nodeEnv === 'production' && (!accessSecret || !refreshSecret)) {
    throw new Error(
      'Production requires JWT_ACCESS_SECRET and JWT_REFRESH_SECRET to be supplied by a secret manager.'
    );
  }

  return Object.freeze({
    nodeEnv,
    isProduction: nodeEnv === 'production',
    isTest: nodeEnv === 'test',
    port: parsePort(source.PORT),
    apiPrefix,
    corsAllowedOrigins: parseOrigins(source.CORS_ALLOWED_ORIGINS),
    logLevel: parseLogLevel(source.LOG_LEVEL),
    rateLimit: Object.freeze({
      windowMs: parsePositiveInt(
        source.RATE_LIMIT_WINDOW_MS,
        60_000,
        'RATE_LIMIT_WINDOW_MS'
      ),
      maxRequests: parsePositiveInt(
        source.RATE_LIMIT_MAX,
        100,
        'RATE_LIMIT_MAX'
      ),
      authMaxRequests: parsePositiveInt(
        source.AUTH_RATE_LIMIT_MAX,
        20,
        'AUTH_RATE_LIMIT_MAX'
      ),
    }),
    db: Object.freeze({
      enabled: parseDatabaseEnabled(source.DB_ENABLED, source),
      host: source.DB_HOST || '127.0.0.1',
      port: parsePort(source.DB_PORT, 'DB_PORT'),
      name: source.DB_NAME || 'ojek_online_dev',
    }),
    auth: Object.freeze({
      accessSecret,
      refreshSecret,
      issuer: source.JWT_ISSUER || '',
      audience: source.JWT_AUDIENCE || '',
      accessTtlSeconds: parsePositiveInt(
        source.JWT_ACCESS_TTL_SECONDS,
        900,
        'JWT_ACCESS_TTL_SECONDS'
      ),
    }),
    runtime: Object.freeze({
      allowLocalServiceRuntime: parseBoolean(source.ALLOW_LOCAL_SERVICE_RUNTIME, false, 'ALLOW_LOCAL_SERVICE_RUNTIME'),
    }),
    rbac: Object.freeze({
      allowLocalRbac: parseBoolean(source.ALLOW_LOCAL_RBAC, false, 'ALLOW_LOCAL_RBAC'),
      approvedPermissions: Object.freeze(
        parseBoolean(source.ALLOW_LOCAL_RBAC, false, 'ALLOW_LOCAL_RBAC')
          ? String(source.LOCAL_APPROVED_PERMISSIONS ?? '')
              .split(',')
              .map((item) => item.trim())
              .filter(Boolean)
          : []
      ),
    }),
    integrations: Object.freeze({
      mapProvider: parseStubProvider(source.MAP_PROVIDER, 'MAP_PROVIDER', 'stub', ['stub']),
      otpProvider: parseStubProvider(source.OTP_PROVIDER, 'OTP_PROVIDER', 'stub', ['stub']),
      pushProvider: parseStubProvider(source.PUSH_PROVIDER, 'PUSH_PROVIDER', 'stub', ['stub']),
      storageProvider: parseStubProvider(source.STORAGE_PROVIDER, 'STORAGE_PROVIDER', 'local_private', [
        'local_private',
      ]),
      localStorageDir: source.LOCAL_STORAGE_DIR || './storage/private',
    }),
  });
}
