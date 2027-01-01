import { createContext, useCallback, useContext, useEffect, useMemo, useState } from 'react';
import { api, clearStoredSession, getStoredSession, setStoredSession } from '../api/client';

const AuthContext = createContext(null);
const CLIENT_TYPE = 'MANAGER_WEB';

export function AuthProvider({ children }) {
  const [session, setSession] = useState(() => getStoredSession());
  const [status, setStatus] = useState(() => (getStoredSession() ? 'ready' : 'idle'));
  const [error, setError] = useState(null);

  useEffect(() => {
    function handleSessionExpired() {
      setSession(null);
      setStatus('idle');
      setError(null);
    }
    window.addEventListener('ojek:session-expired', handleSessionExpired);
    return () => window.removeEventListener('ojek:session-expired', handleSessionExpired);
  }, []);

  const login = useCallback(async ({ identity, password }) => {
    setStatus('loading');
    setError(null);
    try {
      const payload = await api.post(
        '/auth/sessions',
        { identity: identity.trim(), password, clientType: CLIENT_TYPE },
        { auth: false }
      );
      const next = {
        token: payload.data.accessToken,
        refreshToken: payload.data.refreshToken,
        user: payload.data.user,
        simulationMode: payload.meta?.simulationMode === true,
      };
      setStoredSession(next);
      setSession(next);
      setStatus('ready');
      return next;
    } catch (err) {
      setError(err.message);
      setStatus('error');
      throw err;
    }
  }, []);

  const logout = useCallback(async () => {
    try {
      await api.delete('/auth/sessions/current');
    } catch {
      // Sesi lokal tetap dihapus walau backend menolak atau tidak dapat dijangkau.
    }
    clearStoredSession();
    setSession(null);
    setStatus('idle');
    setError(null);
  }, []);

  const value = useMemo(
    () => ({
      session,
      status,
      error,
      isAuthenticated: Boolean(session?.token),
      login,
      logout,
    }),
    [session, status, error, login, logout]
  );

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

// eslint-disable-next-line react-refresh/only-export-components
export function useAuth() {
  const context = useContext(AuthContext);
  if (!context) throw new Error('useAuth harus dipakai di dalam AuthProvider.');
  return context;
}
