import { createHmac, timingSafeEqual } from 'node:crypto';

const MIN_SECRET_BYTES = 32;
const MAX_TOKEN_BYTES = 16 * 1024;

export function isSecureJwtSecret(secret) {
  if (typeof secret !== 'string') return false;
  const normalized = secret.trim();
  if (Buffer.byteLength(normalized, 'utf8') < MIN_SECRET_BYTES) return false;
  if (/^(?:change[-_ ]?me|replace[-_ ]?me|your[-_ ]?secret|secret|password|example)$/i.test(normalized)) {
    return false;
  }
  for (let period = 1; period <= 8; period += 1) {
    if (normalized.length >= period * 4 && normalized === normalized.slice(0, period).repeat(Math.ceil(normalized.length / period)).slice(0, normalized.length)) {
      return false;
    }
  }
  const frequencies = new Map();
  for (const character of normalized) frequencies.set(character, (frequencies.get(character) ?? 0) + 1);
  const entropyPerCharacter = [...frequencies.values()].reduce((entropy, count) => {
    const probability = count / normalized.length;
    return entropy - probability * Math.log2(probability);
  }, 0);
  if (frequencies.size < 8 || entropyPerCharacter < 3.5) return false;
  return true;
}

function assertSecureJwtSecret(secret) {
  if (!isSecureJwtSecret(secret)) {
    throw new Error(`JWT secret must be at least ${MIN_SECRET_BYTES} bytes and must not be a placeholder or repeated character.`);
  }
}

function base64UrlEncode(input) {
  const buf = Buffer.isBuffer(input) ? input : Buffer.from(String(input), 'utf8');
  return buf.toString('base64url');
}

function base64UrlDecodeJson(segment) {
  if (!/^[A-Za-z0-9_-]+$/.test(segment)) throw new Error('Invalid base64url segment.');
  const raw = Buffer.from(segment, 'base64url').toString('utf8');
  if (Buffer.from(raw, 'utf8').toString('base64url') !== segment) {
    throw new Error('Non-canonical base64url segment.');
  }
  return JSON.parse(raw);
}

function isPlainObject(value) {
  return value !== null && typeof value === 'object' && !Array.isArray(value);
}

export function signHs256Jwt(
  payload,
  secret,
  { expiresInSeconds = 900, issuer, audience } = {}
) {
  assertSecureJwtSecret(secret);
  if (!isPlainObject(payload)) {
    throw new TypeError('JWT payload must be a plain object.');
  }
  if (!Number.isSafeInteger(expiresInSeconds) || expiresInSeconds <= 0) {
    throw new TypeError('JWT expiresInSeconds must be a positive safe integer.');
  }
  if (issuer !== undefined && (typeof issuer !== 'string' || !issuer.trim())) {
    throw new TypeError('JWT issuer must be a non-empty string when configured.');
  }
  if (audience !== undefined && (typeof audience !== 'string' || !audience.trim())) {
    throw new TypeError('JWT audience must be a non-empty string when configured.');
  }

  const nowSeconds = Math.floor(Date.now() / 1000);
  if (payload.iss !== undefined && issuer !== undefined && payload.iss !== issuer) {
    throw new TypeError('JWT payload issuer conflicts with configured issuer.');
  }
  if (payload.aud !== undefined && audience !== undefined && payload.aud !== audience) {
    throw new TypeError('JWT payload audience conflicts with configured audience.');
  }
  const expiresAt = payload.exp ?? nowSeconds + expiresInSeconds;
  if (typeof expiresAt !== 'number' || !Number.isFinite(expiresAt) || expiresAt <= nowSeconds) {
    throw new TypeError('JWT exp must be a future NumericDate.');
  }
  if (payload.nbf !== undefined &&
      (typeof payload.nbf !== 'number' || !Number.isFinite(payload.nbf) || payload.nbf > expiresAt)) {
    throw new TypeError('JWT nbf must be a NumericDate no later than exp.');
  }

  const fullPayload = {
    ...payload,
    ...(issuer !== undefined ? { iss: issuer } : {}),
    ...(audience !== undefined ? { aud: audience } : {}),
    iat: payload.iat ?? nowSeconds,
    exp: expiresAt,
  };

  const headerSegment = base64UrlEncode(JSON.stringify({ alg: 'HS256', typ: 'JWT' }));
  const payloadSegment = base64UrlEncode(JSON.stringify(fullPayload));
  const signingInput = `${headerSegment}.${payloadSegment}`;
  const signature = createHmac('sha256', secret).update(signingInput).digest();
  return `${signingInput}.${base64UrlEncode(signature)}`;
}

export function verifyHs256Jwt(token, secret, { issuer, audience } = {}) {
  if (!token || typeof token !== 'string') {
    return { valid: false, reason: 'TOKEN_MISSING' };
  }
  if (typeof secret !== 'string' || secret.length === 0) {
    return { valid: false, reason: 'SECRET_NOT_CONFIGURED' };
  }
  if (!isSecureJwtSecret(secret)) {
    return { valid: false, reason: 'SECRET_INSECURE' };
  }
  if (Buffer.byteLength(token, 'utf8') > MAX_TOKEN_BYTES) {
    return { valid: false, reason: 'TOKEN_MALFORMED' };
  }

  const parts = token.split('.');
  if (parts.length !== 3) {
    return { valid: false, reason: 'TOKEN_MALFORMED' };
  }

  const [headerSegment, payloadSegment, signatureSegment] = parts;
  let header;
  try {
    header = base64UrlDecodeJson(headerSegment);
  } catch {
    return { valid: false, reason: 'TOKEN_MALFORMED' };
  }

  if (!isPlainObject(header)) {
    return { valid: false, reason: 'TOKEN_MALFORMED' };
  }

  if (header.alg !== 'HS256' || header.typ !== 'JWT') {
    return { valid: false, reason: 'TOKEN_UNSUPPORTED_ALG' };
  }

  const expectedSig = createHmac('sha256', secret)
    .update(`${headerSegment}.${payloadSegment}`)
    .digest();

  let providedSig;
  try {
    if (!/^[A-Za-z0-9_-]+$/.test(signatureSegment)) throw new Error('Invalid signature encoding.');
    providedSig = Buffer.from(signatureSegment, 'base64url');
    if (providedSig.toString('base64url') !== signatureSegment) throw new Error('Non-canonical signature.');
  } catch {
    return { valid: false, reason: 'TOKEN_MALFORMED' };
  }

  if (
    providedSig.length !== expectedSig.length ||
    !timingSafeEqual(providedSig, expectedSig)
  ) {
    return { valid: false, reason: 'TOKEN_INVALID_SIGNATURE' };
  }

  let payload;
  try {
    payload = base64UrlDecodeJson(payloadSegment);
  } catch {
    return { valid: false, reason: 'TOKEN_MALFORMED' };
  }
  if (!isPlainObject(payload)) {
    return { valid: false, reason: 'TOKEN_MALFORMED' };
  }

  const nowSeconds = Math.floor(Date.now() / 1000);
  if (typeof payload.exp !== 'number' || !Number.isFinite(payload.exp) || nowSeconds >= payload.exp) {
    return { valid: false, reason: 'TOKEN_EXPIRED' };
  }

  if (payload.nbf !== undefined) {
    if (typeof payload.nbf !== 'number' || !Number.isFinite(payload.nbf) || nowSeconds < payload.nbf) {
      return { valid: false, reason: 'TOKEN_NOT_YET_VALID' };
    }
  }

  if (issuer !== undefined && payload.iss !== issuer) {
    return { valid: false, reason: 'TOKEN_INVALID_ISSUER' };
  }

  if (audience !== undefined) {
    const audList = Array.isArray(payload.aud) ? payload.aud : [payload.aud];
    if (!audList.includes(audience)) {
      return { valid: false, reason: 'TOKEN_INVALID_AUDIENCE' };
    }
  }

  return { valid: true, payload };
}
