import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { API_BASE_URL, SHOW_LOCAL_ACCOUNT_HINT } from '../api/client';
import { OjekBrandEmblem } from '../components/WebShell';
import { StatusBadge } from '../components/StatusBadge';
import { useAuth } from '../state/AuthContext';

export function ManagerLoginPage() {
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
        <section className="stitch-login-brand-panel" aria-label="Identitas Portal Manajer">
          <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
            <OjekBrandEmblem inverse />
            <div style={{ display: 'flex', flexDirection: 'column' }}>
              <span style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: '1rem' }}>
                OJEK ONLINE
              </span>
              <span style={{ fontSize: '0.75rem', opacity: 0.82 }}>
                Portal Manajer (Read-Only)
              </span>
            </div>
          </div>

          <div style={{ display: 'flex', flexDirection: 'column', gap: '12px' }}>
            <h1 tabIndex={-1}>Ringkasan Kinerja &amp; Analitik Agregat</h1>
            <p>
              Akses baca-saja untuk pemantauan agregat layanan dan status transaksi tanpa data
              identitas pribadi (non-PII) dan tanpa mutasi operasional.
            </p>
          </div>

          <div className="stitch-login-panel-foot">
            <span>Mode Baca-Saja &amp; Data Agregat Non-PII</span>
          </div>
        </section>

        <section className="stitch-login-form-panel" aria-labelledby="manager-login-title">
          <div className="login-card-header">
            <StatusBadge label="MGR-001 · Akses baca-saja" tone="info" />
          </div>

          <div>
            <h2 className="page-title" id="manager-login-title">Masuk Portal Manajer</h2>
            <p className="page-subtitle">Gunakan akun Manager yang terdaftar di backend.</p>
          </div>

          <form className="login-form" onSubmit={handleSubmit} aria-describedby="manager-login-note">
            <label className="field-group" htmlFor="manager-email">
              <span className="field-label">Email atau Nomor HP</span>
              <input
                className="field-input"
                id="manager-email"
                name="identity"
                type="text"
                autoComplete="username"
                placeholder="manajer@ojekonline.id"
                required
                value={identity}
                onChange={(event) => setIdentity(event.target.value)}
              />
            </label>

            <div className="field-group">
              <label className="field-label" htmlFor="manager-password">Kata Sandi</label>
              <div className="password-field-wrap">
                <input
                  className="field-input"
                  id="manager-password"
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

            <div className="state-card state-read-only" id="manager-login-note" role="note">
              <strong>Sesi backend ({API_BASE_URL})</strong>
              <p className="page-subtitle">
                Portal tetap read-only dan laporan yang masih menunggu gate TD/CR tidak akan
                menampilkan angka rekaan.
              </p>
            </div>

            {SHOW_LOCAL_ACCOUNT_HINT ? (
              <div className="state-card state-read-only" role="note">
                <strong>Akun untuk lingkungan lokal</strong>
                <p className="page-subtitle">Gunakan akun contoh Manajer saat backend lokal diaktifkan.</p>
                <button
                  type="button"
                  className="btn btn-secondary"
                  onClick={() => { setIdentity('manager@simulasi.test'); setPassword('simulasi123'); }}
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
              {isSubmitting ? 'Memeriksa kredensial...' : 'Masuk'}
            </button>
          </form>
        </section>
      </div>
    </main>
  );
}
