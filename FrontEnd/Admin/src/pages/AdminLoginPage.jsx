import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { API_BASE_URL, SHOW_LOCAL_ACCOUNT_HINT } from '../api/client';
import { OjekBrandEmblem } from '../components/WebShell';
import { StatusBadge } from '../components/StatusBadge';
import { useAuth } from '../state/AuthContext';

export function AdminLoginPage() {
  const navigate = useNavigate();
  const { login, status, error } = useAuth();
  const [identity, setIdentity] = useState('');
  const [password, setPassword] = useState('');
  const [showPassword, setShowPassword] = useState(false);

  const isSubmitting = status === 'loading';

  async function handleSubmit(event) {
    event.preventDefault();
    try {
      await login({ identity, password });
      navigate('/dashboard', { replace: true });
    } catch {
      // Pesan ditampilkan dari state AuthContext.
    }
  }

  return (
    <main className="login-page">
      <div className="stitch-login-shell">
        <section className="stitch-login-brand-panel" aria-label="Identitas Portal Admin">
          <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
            <OjekBrandEmblem inverse />
            <div style={{ display: 'flex', flexDirection: 'column' }}>
              <span style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: '1rem' }}>
                OJEK ONLINE
              </span>
              <span style={{ fontSize: '0.75rem', opacity: 0.82 }}>
                Portal Admin Operasional
              </span>
            </div>
          </div>

          <div style={{ display: 'flex', flexDirection: 'column', gap: '12px' }}>
            <h1 tabIndex={-1}>Pengawasan Operasional &amp; Verifikasi Mitra</h1>
            <p>
              Akses terbatas untuk tim Admin terdaftar. Seluruh akses dokumen privat dan
              perubahan status dicatat ke audit log.
            </p>
          </div>

          <div className="stitch-login-panel-foot">
            <span>Proteksi RBAC Default-Deny (TD-29)</span>
          </div>
        </section>

        <section className="stitch-login-form-panel" aria-labelledby="admin-login-title">
          <div className="login-card-header">
            <StatusBadge label="ADM-001 · Login Admin" tone="info" />
          </div>

          <div>
            <h2 className="page-title" id="admin-login-title">Masuk Portal Admin</h2>
            <p className="page-subtitle">
              Gunakan kredensial akun Admin yang telah disediakan pengelola sistem.
            </p>
          </div>

          <form className="login-form" onSubmit={handleSubmit} aria-describedby="admin-login-note">
            <label className="field-group" htmlFor="admin-email">
              <span className="field-label">Email atau Nomor HP Admin</span>
              <input
                className="field-input"
                id="admin-email"
                name="identity"
                type="text"
                autoComplete="username"
                placeholder="admin@ojekonline.id"
                required
                value={identity}
                onChange={(event) => setIdentity(event.target.value)}
              />
            </label>

            <div className="field-group">
              <label className="field-label" htmlFor="admin-password">Kata Sandi</label>
              <div className="password-field-wrap">
                <input
                  className="field-input"
                  id="admin-password"
                  name="password"
                  type={showPassword ? 'text' : 'password'}
                  autoComplete="current-password"
                  required
                  value={password}
                  onChange={(event) => setPassword(event.target.value)}
                />
                <button
                  type="button"
                  className="password-toggle-btn"
                  aria-label={showPassword ? 'Sembunyikan kata sandi' : 'Tampilkan kata sandi'}
                  onClick={() => setShowPassword((prev) => !prev)}
                >
                  {showPassword ? 'Tutup' : 'Lihat'}
                </button>
              </div>
            </div>

            {error ? (
              <p className="form-error" role="alert">{error}</p>
            ) : null}

            <div className="login-backend-note" id="admin-login-note" role="note">
              <strong>Sesi backend ({API_BASE_URL})</strong>
              <p>
                Sesi Admin menggunakan otentikasi khusus ADMIN_WEB dan tidak menerima peran
                Pelanggan, Driver, atau Manajer.
              </p>
            </div>

            {SHOW_LOCAL_ACCOUNT_HINT ? (
              <div className="login-backend-note" role="note">
                <strong>Akun untuk lingkungan lokal</strong>
                <p>Gunakan akun contoh Admin saat backend lokal diaktifkan.</p>
                <button
                  type="button"
                  className="btn btn-secondary"
                  onClick={() => { setIdentity('admin@simulasi.test'); setPassword('simulasi123'); }}
                >
                  Isi akun lokal
                </button>
              </div>
            ) : null}

            <button
              type="submit"
              className="btn btn-primary btn-pill login-submit"
              disabled={isSubmitting}
            >
              {isSubmitting ? 'Memeriksa kredensial...' : 'Masuk ke Dashboard'}
            </button>
          </form>
        </section>
      </div>
    </main>
  );
}
