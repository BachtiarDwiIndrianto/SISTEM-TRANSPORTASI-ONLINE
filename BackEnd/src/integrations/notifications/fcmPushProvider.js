import { createSign } from 'node:crypto';
import { AppError } from '../../middlewares/errorHandler.js';

const TOKEN_URL = 'https://oauth2.googleapis.com/token';

function encode(value) { return Buffer.from(JSON.stringify(value)).toString('base64url'); }

export function createFcmPushProvider({ projectId, serviceAccountJson, fetchImpl = fetch, now = () => Date.now() }) {
  let account;
  try { account = JSON.parse(serviceAccountJson); } catch { account = null; }
  if (!projectId || !account?.client_email || !account?.private_key) {
    throw new AppError(503, 'FCM_NOT_CONFIGURED', 'Konfigurasi akun layanan FCM belum lengkap.');
  }
  let accessToken = null;
  let tokenExpiry = 0;

  async function authorize() {
    if (accessToken && tokenExpiry > now() + 60_000) return accessToken;
    const issuedAt = Math.floor(now() / 1000);
    const unsigned = `${encode({ alg: 'RS256', typ: 'JWT' })}.${encode({ iss: account.client_email, scope: 'https://www.googleapis.com/auth/firebase.messaging', aud: TOKEN_URL, iat: issuedAt, exp: issuedAt + 3600 })}`;
    const signer = createSign('RSA-SHA256');
    signer.update(unsigned);
    const assertion = `${unsigned}.${signer.sign(account.private_key, 'base64url')}`;
    const response = await fetchImpl(TOKEN_URL, { method: 'POST', headers: { 'Content-Type': 'application/x-www-form-urlencoded' }, body: new URLSearchParams({ grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer', assertion }).toString() });
    const result = await response.json().catch(() => ({}));
    if (!response.ok || typeof result.access_token !== 'string') throw new AppError(502, 'FCM_AUTH_FAILED', 'Autentikasi ke FCM gagal.');
    accessToken = result.access_token;
    tokenExpiry = now() + Number(result.expires_in || 3600) * 1000;
    return accessToken;
  }

  return Object.freeze({
    getDescriptor: () => Object.freeze({ name: 'notifications', provider: 'fcm', active: true, isStub: false }),
    sendPush: async ({ token, title, body, data = {} }) => {
      const response = await fetchImpl(`https://fcm.googleapis.com/v1/projects/${encodeURIComponent(projectId)}/messages:send`, {
        method: 'POST', headers: { Authorization: `Bearer ${await authorize()}`, 'Content-Type': 'application/json' },
        body: JSON.stringify({
          message: {
            token,
            notification: { title, body },
            android: { notification: { channel_id: 'order_updates' } },
            apns: { payload: { aps: { sound: 'default' } } },
            data: Object.fromEntries(Object.entries(data).map(([key, value]) => [key, String(value)])),
          },
        }),
      });
      const result = await response.json().catch(() => ({}));
      if (!response.ok) return { sent: false, invalidToken: [400, 404].includes(response.status), providerCode: result.error?.status ?? 'FCM_SEND_FAILED' };
      return { sent: true, messageId: result.name ?? null };
    },
  });
}
