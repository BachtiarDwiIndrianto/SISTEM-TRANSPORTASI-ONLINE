const DEFAULT_BASE_URL = 'http://localhost:3000/api/v1';
const SESSION_KEY = 'ojek-admin-session';

export const API_BASE_URL = (import.meta.env.VITE_API_BASE_URL || DEFAULT_BASE_URL).replace(
  /\/$/,
  ''
);
export const SHOW_LOCAL_ACCOUNT_HINT = import.meta.env.DEV && (() => {
  try {
    return ['localhost', '127.0.0.1'].includes(new URL(API_BASE_URL).hostname);
  } catch {
    return false;
  }
})();

export class ApiError extends Error {
  constructor({ status, code, message, details = [] }) {
    super(message);
    this.name = 'ApiError';
    this.status = status;
    this.code = code;
    this.details = details;
  }

  get isGated() {
    return (
      this.status === 501 ||
      this.code === 'FEATURE_GATED_TBD' ||
      this.code?.includes('NOT_ENABLED') ||
      this.code?.includes('NOT_AUTHORIZED')
    );
  }

  get isUnauthorized() {
    return this.status === 401;
  }

  get gateIds() {
    const ids = [];
    for (const detail of this.details ?? []) {
      if (!detail || typeof detail !== 'object') continue;
      if (detail.gateId) {
        ids.push(...String(detail.gateId).split(',').map((item) => item.trim()));
      }
      if (Array.isArray(detail.gates)) ids.push(...detail.gates);
      if (Array.isArray(detail.gateIds)) ids.push(...detail.gateIds);
    }
    return [...new Set(ids.filter(Boolean))];
  }
}

export function getStoredSession() {
  try {
    const raw = sessionStorage.getItem(SESSION_KEY);
    if (!raw) return null;
    const parsed = JSON.parse(raw);
    return parsed?.token && parsed?.user ? parsed : null;
  } catch {
    return null;
  }
}

export function setStoredSession(session) {
  sessionStorage.setItem(SESSION_KEY, JSON.stringify(session));
}

export function clearStoredSession() {
  sessionStorage.removeItem(SESSION_KEY);
  window.dispatchEvent(new Event('ojek:session-expired'));
}

async function send(path, { method, body, auth, token }) {
  const headers = { 'X-Client-Type': 'ADMIN_WEB' };
  if (body !== undefined) headers['Content-Type'] = 'application/json';
  if (auth && token) headers.Authorization = `Bearer ${token}`;

  try {
    return await fetch(`${API_BASE_URL}${path}`, {
      method,
      headers,
      body: body === undefined ? undefined : JSON.stringify(body),
    });
  } catch {
    throw new ApiError({
      status: 0,
      code: 'NETWORK_ERROR',
      message: 'Backend tidak dapat dijangkau. Periksa alamat API dan koneksi jaringan.',
    });
  }
}

async function parseResponse(response) {
  let payload;
  try {
    payload = await response.json();
  } catch {
    payload = null;
  }

  if (!response.ok) {
    const error = payload?.error ?? {};
    throw new ApiError({
      status: response.status,
      code: error.code ?? 'REQUEST_FAILED',
      message: error.message ?? `Permintaan gagal dengan status ${response.status}.`,
      details: error.details ?? [],
    });
  }

  return payload ?? {};
}

export async function request(path, { method = 'GET', body, auth = true, retryAuth = true } = {}) {
  const session = getStoredSession();
  let response = await send(path, { method, body, auth, token: session?.token });

  if (auth && response.status === 401 && retryAuth && session?.refreshToken) {
    try {
      const refreshed = await parseResponse(await send('/auth/sessions/refresh', {
        method: 'POST',
        body: { refreshToken: session.refreshToken },
        auth: false,
      }));
      const nextSession = {
        ...session,
        token: refreshed.data.accessToken,
        refreshToken: refreshed.data.refreshToken,
        user: refreshed.data.user ?? session.user,
      };
      setStoredSession(nextSession);
      response = await send(path, { method, body, auth, token: nextSession.token });
    } catch (error) {
      if (!(error instanceof ApiError) || ![401, 403].includes(error.status)) throw error;
      clearStoredSession();
      throw error;
    }
  }

  return parseResponse(response);
}

export async function getPrivateFile(path) {
  const session = getStoredSession();
  let response = await send(path, { method: 'GET', auth: true, token: session?.token });
  if (response.status === 401 && session?.refreshToken) {
    try {
      const refreshed = await parseResponse(await send('/auth/sessions/refresh', {
        method: 'POST', body: { refreshToken: session.refreshToken }, auth: false,
      }));
      const nextSession = {
        ...session,
        token: refreshed.data.accessToken,
        refreshToken: refreshed.data.refreshToken,
        user: refreshed.data.user ?? session.user,
      };
      setStoredSession(nextSession);
      response = await send(path, { method: 'GET', auth: true, token: nextSession.token });
    } catch (error) {
      if (!(error instanceof ApiError) || ![401, 403].includes(error.status)) throw error;
      clearStoredSession();
      throw error;
    }
  }
  if (!response.ok) await parseResponse(response);
  return response.blob();
}

export const api = {
  get: (path, options) => request(path, { ...options, method: 'GET' }),
  post: (path, body, options) => request(path, { ...options, method: 'POST', body }),
  patch: (path, body, options) => request(path, { ...options, method: 'PATCH', body }),
  delete: (path, options) => request(path, { ...options, method: 'DELETE' }),
};
