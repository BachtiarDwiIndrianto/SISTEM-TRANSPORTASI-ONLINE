import { createHash, randomBytes, randomInt, randomUUID } from 'node:crypto';
import argon2 from 'argon2';
import { AppError } from '../middlewares/errorHandler.js';
import { ROLES, ROLE_CLIENT_TYPE_MAP } from '../config/constants.js';
import { signHs256Jwt } from '../utils/jwt.js';

const OTP_TTL_SECONDS = 300;
const OTP_MAX_ATTEMPTS = 5;
const RESEND_COOLDOWN_SECONDS = 60;
const SESSION_TTL_SECONDS = 7 * 24 * 60 * 60;
const DEV_OTP_CODE = process.env.DEV_OTP_CODE || '123456';

function plusSeconds(seconds) {
  return new Date(Date.now() + seconds * 1000);
}

function maskIdentifier(identifier) {
  if (!identifier) return '';
  if (identifier.includes('@')) {
    const [local, domain] = identifier.split('@');
    return `${local.slice(0, 2)}***@${domain}`;
  }
  return `${identifier.slice(0, 4)}***${identifier.slice(-2)}`;
}

function lookupHash(token) {
  return createHash('sha256').update(token).digest('hex');
}

function localPermissions(config, role) {
  if (!config?.rbac?.allowLocalRbac) return [];
  const prefixes = role === ROLES.ADMIN ? ['admin.', 'promo.'] : [];
  return (config.rbac.approvedPermissions ?? []).filter((permission) =>
    prefixes.some((prefix) => permission.startsWith(prefix))
  );
}

function assertPublicRole(role) {
  if (role !== ROLES.CUSTOMER && role !== ROLES.DRIVER) {
    throw new AppError(
      403,
      'ROLE_SIGNUP_FORBIDDEN',
      'Pendaftaran publik hanya diperbolehkan untuk peran customer atau driver.'
    );
  }
}

async function createChallenge(connection, { identifier, channel, purpose, code = DEV_OTP_CODE }) {
  const id = randomUUID();
  const codeHash = await argon2.hash(code);
  await connection.execute(
    `INSERT INTO otp_challenges
      (id, identifier, channel, purpose, code_hash, expires_at, attempts, max_attempts)
     VALUES ($1, $2, $3, $4, $5, $6, 0, $7)`,
    [id, identifier, channel, purpose, codeHash, plusSeconds(OTP_TTL_SECONDS), OTP_MAX_ATTEMPTS]
  );
  return { id, code };
}

function otpCodeFor(config) {
  return config?.integrations?.otpProvider === 'twilio'
    ? String(randomInt(100_000, 1_000_000))
    : DEV_OTP_CODE;
}

function includeDevelopmentCode(config) {
  return !config?.isProduction && config?.integrations?.otpProvider !== 'twilio';
}

function assertOtpChannel(config, channel) {
  if (config?.integrations?.otpProvider === 'twilio' && channel !== 'SMS') {
    throw new AppError(503, 'OTP_CHANNEL_NOT_CONFIGURED', 'Pengiriman OTP email belum dikonfigurasi. Gunakan nomor ponsel.');
  }
}

async function deliverOtp({ db, config, otpProvider, challenge, identifier, channel, purpose }) {
  if (config?.integrations?.otpProvider !== 'twilio') return;
  try {
    await otpProvider.sendOtp({ identifier, channel, code: challenge.code, purpose });
  } catch (error) {
    await db.query('UPDATE otp_challenges SET superseded_at = NOW() WHERE id = $1 AND superseded_at IS NULL', [challenge.id]);
    throw error;
  }
}

async function findUserByIdentifier(db, identifier) {
  const [rows] = await db.query(
    'SELECT id, public_id, name, phone, email, role, account_status, password_hash, phone_verified_at, email_verified_at FROM users WHERE phone = $1 OR email = $2 LIMIT 1',
    [identifier, identifier]
  );
  return rows[0] ?? null;
}

async function findDriverByUserId(db, userId) {
  if (!userId) return null;
  const [rows] = await db.query(
    'SELECT id, verification_status FROM drivers WHERE user_id = $1 LIMIT 1',
    [userId]
  );
  return rows[0] ?? null;
}

async function issueSession({ db, config, user, driver }) {
  const sessionId = randomUUID();
  const refreshToken = randomBytes(48).toString('base64url');
  const refreshHash = await argon2.hash(refreshToken);

  await db.query(
    `INSERT INTO user_sessions
      (id, user_id, client_type, refresh_token_hash, refresh_token_lookup, expires_at)
     VALUES ($1, $2, $3, $4, $5, $6)`,
    [
      sessionId,
      user.id,
      ROLE_CLIENT_TYPE_MAP[user.role],
      refreshHash,
      lookupHash(refreshToken),
      plusSeconds(SESSION_TTL_SECONDS),
    ]
  );

  const accessToken = signHs256Jwt(
    {
      sub: user.public_id,
      role: user.role,
      clientType: ROLE_CLIENT_TYPE_MAP[user.role],
      sid: sessionId,
      accountStatus: user.account_status,
      driverId: driver?.id ? String(driver.id) : undefined,
      driverVerificationStatus: driver?.verification_status ?? undefined,
      permissions: localPermissions(config, user.role),
    },
    config.auth.accessSecret,
    {
      expiresInSeconds: config.auth.accessTtlSeconds,
      issuer: config.auth.issuer || undefined,
      audience: config.auth.audience || undefined,
    }
  );

  return {
    data: {
      accessToken,
      refreshToken,
      tokenType: 'Bearer',
      expiresInSeconds: config.auth.accessTtlSeconds,
      user: {
        id: user.public_id,
        name: user.name,
        phone: user.phone ?? null,
        email: user.email ?? null,
        role: user.role,
        clientType: ROLE_CLIENT_TYPE_MAP[user.role],
        accountStatus: user.account_status,
        driverVerificationStatus: driver?.verification_status ?? null,
      },
    },
  };
}

export async function registerUser({ db, body, config, otpProvider }) {
  assertPublicRole(body.role);
  if (typeof body.password !== 'string' || body.password.length < 8) {
    throw new AppError(400, 'WEAK_PASSWORD', 'Kata sandi minimal 8 karakter.');
  }
  if (!body.phone && !body.email) {
    throw new AppError(400, 'IDENTITY_REQUIRED', 'Nomor HP atau email wajib diisi.');
  }

  const identifier = body.phone || body.email;
  const channel = body.phone ? 'SMS' : 'EMAIL';
  assertOtpChannel(config, channel);
  const code = otpCodeFor(config);
  const publicId = randomUUID();
  const passwordHash = await argon2.hash(body.password);

  try {
    const challenge = await db.withTransaction(async (connection) => {
      const [insert] = await connection.execute(
        `INSERT INTO users
          (public_id, name, phone, email, gender, password_hash, role, account_status)
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
         RETURNING id`,
        [
          publicId,
          body.name.trim(),
          body.phone ?? null,
          body.email ?? null,
          body.gender ?? null,
          passwordHash,
          body.role,
          'PENDING_OTP',
        ]
      );
      const userId = insert[0].id;

      if (body.role === ROLES.DRIVER) {
        await connection.execute(
          `INSERT INTO drivers (user_id, verification_status, availability_status)
           VALUES ($1, 'PENDING', 'OFFLINE')`,
          [userId]
        );
      }

      return createChallenge(connection, { identifier, channel, purpose: 'REGISTRATION', code });
    });

    try {
      await deliverOtp({ db, config, otpProvider, challenge, identifier, channel, purpose: 'REGISTRATION' });
    } catch (error) {
      await db.withTransaction(async (connection) => {
        await connection.execute('DELETE FROM drivers WHERE user_id = (SELECT id FROM users WHERE public_id = $1)', [publicId]);
        await connection.execute('DELETE FROM otp_challenges WHERE id = $1', [challenge.id]);
        await connection.execute("DELETE FROM users WHERE public_id = $1 AND account_status = 'PENDING_OTP'", [publicId]);
      });
      throw error;
    }

    return {
      status: 201,
      data: {
        userId: publicId,
        role: body.role,
        challengeId: challenge.id,
        identifier: maskIdentifier(identifier),
        channel,
        expiresInSeconds: OTP_TTL_SECONDS,
        ...(includeDevelopmentCode(config) ? { devCode: challenge.code } : {}),
      },
    };
  } catch (error) {
    if (error?.code === 'ER_DUP_ENTRY' || error?.code === '23505') {
      throw new AppError(409, 'IDENTITY_ALREADY_REGISTERED', 'Nomor HP atau email sudah terdaftar.');
    }
    throw error;
  }
}

export async function verifyOtp({ db, challengeId, code }) {
  const [rows] = await db.query(
    'SELECT id, identifier, channel, purpose, code_hash, expires_at, attempts, max_attempts, consumed_at, superseded_at FROM otp_challenges WHERE id = $1 LIMIT 1',
    [challengeId]
  );
  const challenge = rows[0];
  if (!challenge) throw new AppError(404, 'OTP_CHALLENGE_NOT_FOUND', 'Tantangan OTP tidak ditemukan.');
  if (challenge.consumed_at) throw new AppError(409, 'OTP_ALREADY_USED', 'Kode OTP sudah digunakan.');
  if (challenge.superseded_at) {
    throw new AppError(409, 'OTP_SUPERSEDED', 'Kode OTP sudah digantikan oleh kode baru.');
  }
  if (new Date(challenge.expires_at).getTime() <= Date.now()) {
    throw new AppError(410, 'OTP_EXPIRED', 'Kode OTP telah kedaluwarsa.');
  }
  if (challenge.attempts >= challenge.max_attempts) {
    throw new AppError(429, 'OTP_TOO_MANY_ATTEMPTS', 'Percobaan OTP terlalu banyak. Minta kode baru.');
  }

  const matches = await argon2.verify(challenge.code_hash, code);
  if (!matches) {
    await db.query('UPDATE otp_challenges SET attempts = attempts + 1 WHERE id = $1', [challengeId]);
    throw new AppError(401, 'OTP_INVALID', 'Kode OTP tidak valid.');
  }

  const verifiedColumn = challenge.channel === 'EMAIL' ? 'email_verified_at' : 'phone_verified_at';
  const identifierColumn = challenge.channel === 'EMAIL' ? 'email' : 'phone';

  const user = await db.withTransaction(async (connection) => {
    await connection.execute(
      'UPDATE otp_challenges SET consumed_at = NOW() WHERE id = $1 AND consumed_at IS NULL',
      [challengeId]
    );
    if (challenge.purpose === 'REGISTRATION') {
      await connection.execute(
        `UPDATE users
         SET ${verifiedColumn} = NOW(), account_status = $1
         WHERE ${identifierColumn} = $2`,
        ['ACTIVE', challenge.identifier]
      );
    }
    const [found] = await connection.execute(
      'SELECT public_id, role FROM users WHERE ' + identifierColumn + ' = $1 LIMIT 1',
      [challenge.identifier]
    );
    return found[0] ?? null;
  });

  if (!user) throw new AppError(404, 'USER_NOT_FOUND', 'Akun untuk identitas ini tidak ditemukan.');

  return {
    data: {
      userId: user.public_id,
      role: user.role,
      verifiedChannel: challenge.channel,
      accountStatus: challenge.purpose === 'REGISTRATION' ? 'ACTIVE' : null,
      purpose: challenge.purpose,
    },
  };
}

export async function resendOtp({ db, challengeId, config, otpProvider }) {
  const [rows] = await db.query(
    'SELECT id, identifier, channel, purpose, created_at, consumed_at, superseded_at FROM otp_challenges WHERE id = $1 LIMIT 1',
    [challengeId]
  );
  const previous = rows[0];
  if (!previous) throw new AppError(404, 'OTP_CHALLENGE_NOT_FOUND', 'Tantangan OTP tidak ditemukan.');
  if (previous.consumed_at) throw new AppError(409, 'OTP_ALREADY_USED', 'Kode OTP sudah digunakan.');
  if (previous.superseded_at) throw new AppError(409, 'OTP_SUPERSEDED', 'Kode OTP sudah digantikan.');

  const ageSeconds = (Date.now() - new Date(previous.created_at).getTime()) / 1000;
  if (ageSeconds < RESEND_COOLDOWN_SECONDS) {
    throw new AppError(429, 'OTP_RESEND_COOLDOWN', 'Tunggu 60 detik sebelum meminta kode baru.');
  }

  const [[recent]] = await db.query(
    'SELECT COUNT(*) AS total FROM otp_challenges WHERE identifier = $1 AND created_at > $2',
    [previous.identifier, plusSeconds(-3600)]
  );
  if (recent.total >= 5) {
    throw new AppError(429, 'OTP_RATE_LIMIT', 'Batas permintaan OTP per jam tercapai.');
  }
  assertOtpChannel(config, previous.channel);
  const code = otpCodeFor(config);

  const challenge = await db.withTransaction(async (connection) => {
    await connection.execute(
      'UPDATE otp_challenges SET superseded_at = NOW() WHERE id = $1 AND superseded_at IS NULL',
      [challengeId]
    );
    return createChallenge(connection, {
      identifier: previous.identifier,
      channel: previous.channel,
      purpose: previous.purpose,
      code,
    });
  });

  await deliverOtp({ db, config, otpProvider, challenge, identifier: previous.identifier, channel: previous.channel, purpose: previous.purpose });

  return {
    data: {
      challengeId: challenge.id,
      expiresInSeconds: OTP_TTL_SECONDS,
      ...(includeDevelopmentCode(config) ? { devCode: challenge.code } : {}),
      identifier: maskIdentifier(previous.identifier),
    },
  };
}

export async function createSession({ db, config, body }) {
  const identity = body.identity || body.phone || body.email;
  if (typeof identity !== 'string' || !identity.trim()) {
    throw new AppError(400, 'IDENTITY_REQUIRED', 'Identitas login wajib diisi.');
  }
  if (typeof body.password !== 'string' || !body.password) {
    throw new AppError(400, 'PASSWORD_REQUIRED', 'Kata sandi wajib diisi.');
  }

  const user = await findUserByIdentifier(db, identity.trim());
  if (!user || !(await argon2.verify(user.password_hash, body.password))) {
    throw new AppError(401, 'INVALID_CREDENTIALS', 'Identitas atau kata sandi tidak valid.');
  }
  if (!user.phone_verified_at && !user.email_verified_at) {
    throw new AppError(403, 'IDENTITY_NOT_VERIFIED', 'Identitas akun belum diverifikasi.');
  }
  if (user.account_status !== 'ACTIVE') {
    throw new AppError(403, 'ACCOUNT_INACTIVE', 'Akun belum aktif atau sedang dibatasi.');
  }

  const expectedClientType = ROLE_CLIENT_TYPE_MAP[user.role];
  if (body.clientType && body.clientType !== expectedClientType) {
    throw new AppError(403, 'CLIENT_TYPE_FORBIDDEN', 'clientType tidak sesuai dengan peran akun.');
  }

  return issueSession({ db, config, user, driver: await findDriverByUserId(db, user.id) });
}

export async function refreshSession({ db, config, refreshToken }) {
  const [rows] = await db.query(
    `SELECT s.id AS session_id, s.user_id, s.revoked_at, s.expires_at, s.refresh_token_hash,
            u.public_id, u.name, u.phone, u.email, u.role, u.account_status
       FROM user_sessions s
       JOIN users u ON u.id = s.user_id
      WHERE s.refresh_token_lookup = $1
      LIMIT 1`,
    [lookupHash(refreshToken)]
  );
  const session = rows[0];
  if (!session) throw new AppError(401, 'INVALID_REFRESH_TOKEN', 'Token penyegaran tidak valid.');
  if (session.revoked_at || new Date(session.expires_at).getTime() <= Date.now()) {
    throw new AppError(401, 'REFRESH_TOKEN_EXPIRED', 'Token penyegaran sudah tidak berlaku.');
  }
  if (session.account_status !== 'ACTIVE') {
    throw new AppError(403, 'ACCOUNT_INACTIVE', 'Akun sedang tidak aktif.');
  }
  if (!(await argon2.verify(session.refresh_token_hash, refreshToken))) {
    throw new AppError(401, 'INVALID_REFRESH_TOKEN', 'Token penyegaran tidak valid.');
  }

  await db.query(
    'UPDATE user_sessions SET revoked_at = NOW() WHERE id = $1 AND revoked_at IS NULL',
    [session.session_id]
  );

  return issueSession({
    db,
    config,
    user: {
      id: session.user_id,
      public_id: session.public_id,
      name: session.name,
      phone: session.phone,
      email: session.email,
      role: session.role,
      account_status: session.account_status,
    },
    driver: await findDriverByUserId(db, session.user_id),
  });
}

export async function requestPasswordReset({ db, body, config, otpProvider }) {
  const identity = body.identity || body.phone || body.email;
  if (typeof identity !== 'string' || !identity.trim()) {
    throw new AppError(400, 'IDENTITY_REQUIRED', 'Identitas akun wajib diisi.');
  }

  const user = await findUserByIdentifier(db, identity.trim());
  if (!user) {
    return {
      data: {
        requested: true,
        identifier: maskIdentifier(identity.trim()),
        challengeId: null,
        ...(config?.isProduction ? {} : { devCode: null }),
      },
    };
  }

  const identifier = user.phone || user.email;
  const channel = user.phone ? 'SMS' : 'EMAIL';
  assertOtpChannel(config, channel);
  const code = otpCodeFor(config);
  const challenge = await createChallenge(db, {
    identifier,
    channel,
    purpose: 'PASSWORD_RESET',
    code,
  });
  await deliverOtp({ db, config, otpProvider, challenge, identifier, channel, purpose: 'PASSWORD_RESET' });

  return {
    data: {
      requested: true,
      identifier: maskIdentifier(identifier),
      challengeId: challenge.id,
      ...(includeDevelopmentCode(config) ? { devCode: challenge.code } : {}),
    },
  };
}

export async function confirmPasswordReset({ db, challengeId, code, newPassword }) {
  if (typeof newPassword !== 'string' || newPassword.length < 8) {
    throw new AppError(400, 'WEAK_PASSWORD', 'Kata sandi baru minimal 8 karakter.');
  }
  const verified = await verifyOtp({ db, challengeId, code });
  if (verified.data.purpose !== 'PASSWORD_RESET') {
    throw new AppError(422, 'OTP_PURPOSE_MISMATCH', 'Kode OTP tidak digunakan untuk reset kata sandi.');
  }

  const passwordHash = await argon2.hash(newPassword);
  const [rows] = await db.query(
    'SELECT identifier, channel FROM otp_challenges WHERE id = $1 LIMIT 1',
    [challengeId]
  );
  const challenge = rows[0];
  const identifierColumn = challenge?.channel === 'EMAIL' ? 'email' : 'phone';
  const identifier = challenge?.identifier;

  await db.query(
    `UPDATE users SET password_hash = $1 WHERE ${identifierColumn} = $2`,
    [passwordHash, identifier]
  );
  await db.query(
    'UPDATE user_sessions SET revoked_at = NOW() WHERE user_id = (SELECT id FROM users WHERE ' +
      identifierColumn +
      ' = $1) AND revoked_at IS NULL',
    [identifier]
  );

  return { data: { passwordReset: true, userId: verified.data.userId } };
}

export async function isSessionRevoked({ db, sessionId }) {
  if (!db?.isEnabled?.()) return false;
  const [rows] = await db.query(
    'SELECT revoked_at, expires_at FROM user_sessions WHERE id = $1 LIMIT 1',
    [sessionId]
  );
  const session = rows[0];
  if (!session) return true;
  return Boolean(session.revoked_at) || new Date(session.expires_at).getTime() <= Date.now();
}

export async function revokeSession({ db, sessionId }) {
  await db.query(
    'UPDATE user_sessions SET revoked_at = NOW() WHERE id = $1 AND revoked_at IS NULL',
    [sessionId]
  );
  return { data: { sessionId, revoked: true } };
}
