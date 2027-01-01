const SENSITIVE_KEYS = new Set([
  'password',
  'newpassword',
  'new_password',
  'oldpassword',
  'old_password',
  'currentpassword',
  'passwordhash',
  'password_hash',
  'otp',
  'otpcode',
  'otp_code',
  'code',
  'pin',
  'token',
  'secret',
  'apikey',
  'api_key',
  'x-api-key',
  'cookie',
  'set-cookie',
  'authorization',
  'refreshtoken',
  'refresh_token',
  'accesstoken',
  'access_token',
  'documentnumber',
  'filebase64',
  'nomor_dokumen',
  'nomor_ktp',
  'nomor_sim',
  'stnknumber',
  'no_stnk',
]);

export function redactSensitiveData(input) {
  if (Array.isArray(input)) {
    return input.map((item) => redactSensitiveData(item));
  }
  if (!input || typeof input !== 'object') {
    return input;
  }
  const output = {};
  for (const [key, value] of Object.entries(input)) {
    if (SENSITIVE_KEYS.has(key.toLowerCase())) {
      output[key] = '[REDACTED]';
    } else if (value && typeof value === 'object') {
      output[key] = redactSensitiveData(value);
    } else {
      output[key] = value;
    }
  }
  return output;
}

export function buildAuditEntry({
  requestId,
  actorId,
  actorRole,
  action,
  targetType,
  targetId,
  metadata = {},
}) {
  return Object.freeze({
    requestId: requestId ?? null,
    actorId: actorId ?? null,
    actorRole: actorRole ?? null,
    action,
    targetType,
    targetId: targetId ?? null,
    metadata: redactSensitiveData(metadata),
    createdAt: new Date().toISOString(),
  });
}
