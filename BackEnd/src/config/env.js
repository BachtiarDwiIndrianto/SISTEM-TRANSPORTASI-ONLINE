import 'dotenv/config';
import path from 'node:path';
import { isSecureJwtSecret } from '../utils/jwt.js';

const DEFAULT_ORIGINS = ['http://localhost:5173', 'http://localhost:5174'];
const VALID_NODE_ENVS = new Set(['development', 'test', 'production']);
const VALID_LOG_LEVELS = new Set(['error', 'warn', 'info', 'http', 'verbose', 'debug', 'silly']);

function parsePort(rawPort, fieldName = 'PORT') {
  if (rawPort === undefined || rawPort === '') return fieldName === 'PORT' ? 3000 : 5432;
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

function parseMapRoutingBaseUrl(rawValue, nodeEnv, mapProvider) {
  const value = String(rawValue ?? '').trim();
  if (!value) {
    if (nodeEnv === 'production' && mapProvider === 'osrm') {
      throw new Error('Production with MAP_PROVIDER=osrm requires MAP_ROUTING_BASE_URL for a managed OSRM endpoint.');
    }
    return '';
  }

  let parsed;
  try {
    parsed = new URL(value);
  } catch {
    throw new Error('MAP_ROUTING_BASE_URL must be a valid http(s) URL.');
  }
  if (!['http:', 'https:'].includes(parsed.protocol) || !parsed.hostname || parsed.username || parsed.password || parsed.search || parsed.hash) {
    throw new Error('MAP_ROUTING_BASE_URL must be an http(s) URL without credentials, query, or fragment.');
  }
  if (nodeEnv === 'production' && parsed.hostname === 'router.project-osrm.org') {
    throw new Error('Production must use a managed OSRM endpoint, not the shared OSRM demo server.');
  }
  return value.replace(/\/+$/, '');
}

function parseMidtransEnvironment(rawValue) {
  const value = String(rawValue ?? 'sandbox').trim().toLowerCase();
  if (!['sandbox', 'production'].includes(value)) {
    throw new Error('MIDTRANS_ENVIRONMENT must be sandbox or production.');
  }
  return value;
}

function parseMidtransNotificationUrl(rawValue) {
  const value = String(rawValue ?? '').trim();
  if (!value) return '';
  let parsed;
  try {
    parsed = new URL(value);
  } catch {
    throw new Error('MIDTRANS_NOTIFICATION_URL must be a valid HTTPS URL.');
  }
  if (parsed.protocol !== 'https:' || !parsed.hostname || parsed.username || parsed.password || parsed.search || parsed.hash) {
    throw new Error('MIDTRANS_NOTIFICATION_URL must be HTTPS without credentials, query, or fragment.');
  }
  return value.replace(/\/+$/, '');
}

function parsePrivateStorageDirectory(rawValue, nodeEnv) {
  const value = String(rawValue ?? './storage/private').trim();
  if (!value) throw new Error('LOCAL_STORAGE_DIR must not be empty.');
  if (nodeEnv === 'production' && !path.isAbsolute(value)) {
    throw new Error('Production LOCAL_STORAGE_DIR must be an absolute path on a persistent private volume.');
  }
  return path.resolve(value);
}

export function loadEnv(overrides = {}) {
  const source = { ...process.env, ...overrides };
  const nodeEnv = parseNodeEnv(source.NODE_ENV);
  const apiPrefix = parseApiPrefix(source.API_PREFIX);
  const mapProvider = parseStubProvider(source.MAP_PROVIDER, 'MAP_PROVIDER', 'stub', ['stub', 'osrm']);
  const mapRoutingBaseUrl = parseMapRoutingBaseUrl(source.MAP_ROUTING_BASE_URL, nodeEnv, mapProvider);
  const otpProvider = parseStubProvider(source.OTP_PROVIDER, 'OTP_PROVIDER', 'stub', ['stub', 'twilio']);
  const twilioAccountSid = String(source.TWILIO_ACCOUNT_SID ?? '').trim();
  const twilioAuthToken = String(source.TWILIO_AUTH_TOKEN ?? '').trim();
  const twilioFromNumber = String(source.TWILIO_FROM_NUMBER ?? '').trim();
  const twilioMessagingServiceSid = String(source.TWILIO_MESSAGING_SERVICE_SID ?? '').trim();
  if (otpProvider === 'twilio' && (
    !/^AC[0-9a-fA-F]{32}$/.test(twilioAccountSid) ||
    !twilioAuthToken ||
    (twilioMessagingServiceSid
      ? !/^MG[0-9a-fA-F]{32}$/.test(twilioMessagingServiceSid)
      : !/^\+[1-9]\d{7,14}$/.test(twilioFromNumber))
  )) {
    throw new Error('Twilio OTP requires a valid account SID, auth token, and sender or messaging service SID.');
  }
  const midtransEnvironment = parseMidtransEnvironment(source.MIDTRANS_ENVIRONMENT);
  const midtransNotificationUrl = parseMidtransNotificationUrl(source.MIDTRANS_NOTIFICATION_URL);
  const midtransServerKey = String(source.MIDTRANS_SERVER_KEY ?? '').trim();
  const midtransNotificationSecret = String(source.MIDTRANS_NOTIFICATION_SECRET ?? '').trim();
  const accessSecret = parseJwtSecret(source.JWT_ACCESS_SECRET, 'JWT_ACCESS_SECRET');
  const refreshSecret = parseJwtSecret(source.JWT_REFRESH_SECRET, 'JWT_REFRESH_SECRET');
  const databaseEnabled = parseDatabaseEnabled(source.DB_ENABLED, source);
  if (nodeEnv === 'production' && (!accessSecret || !refreshSecret)) {
    throw new Error(
      'Production requires JWT_ACCESS_SECRET and JWT_REFRESH_SECRET to be supplied by a secret manager.'
    );
  }

  const localStorageDir = parsePrivateStorageDirectory(source.LOCAL_STORAGE_DIR, nodeEnv);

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
      enabled: databaseEnabled,
      ssl: parseBoolean(source.DB_SSL, nodeEnv === 'production', 'DB_SSL'),
      host: source.DB_HOST || '127.0.0.1',
      port: parsePort(source.DB_PORT, 'DB_PORT'),
      name: source.DB_NAME || 'postgres',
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
      allowRideCheckout: parseBoolean(source.ALLOW_RIDE_CHECKOUT, false, 'ALLOW_RIDE_CHECKOUT'),
      allowFoodDeliveryCheckout: parseBoolean(source.ALLOW_FOOD_DELIVERY_CHECKOUT, false, 'ALLOW_FOOD_DELIVERY_CHECKOUT'),
      allowCr001PilotActivation: parseBoolean(source.ALLOW_CR001_PILOT_ACTIVATION, false, 'ALLOW_CR001_PILOT_ACTIVATION'),
      allowLocalPaymentMock: parseBoolean(source.ALLOW_LOCAL_PAYMENT_MOCK, false, 'ALLOW_LOCAL_PAYMENT_MOCK'),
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
      mapProvider,
      mapRoutingBaseUrl,
      paymentProvider: 'midtrans',
      midtransEnvironment,
      midtransNotificationUrl,
      midtransServerKey,
      midtransNotificationSecret,
      midtransMaxAttempts: parsePositiveInt(source.MIDTRANS_MAX_ATTEMPTS, null, 'MIDTRANS_MAX_ATTEMPTS'),
      otpProvider,
      twilioAccountSid,
      twilioAuthToken,
      twilioFromNumber,
      twilioMessagingServiceSid,
      pushProvider: parseStubProvider(source.PUSH_PROVIDER, 'PUSH_PROVIDER', 'stub', ['stub', 'fcm']),
      fcmProjectId: String(source.FCM_PROJECT_ID ?? '').trim(),
      fcmServiceAccountJson: String(source.FCM_SERVICE_ACCOUNT_JSON ?? '').trim(),
      pushTokenEncryptionKey: String(source.PUSH_TOKEN_ENCRYPTION_KEY ?? '').trim(),
      storageProvider: parseStubProvider(source.STORAGE_PROVIDER, 'STORAGE_PROVIDER', 'local_private', [
        'local_private',
      ]),
      localStorageDir,
    }),
  });
}
