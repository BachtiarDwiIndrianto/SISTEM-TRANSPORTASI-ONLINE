import { useState } from 'react';
import { StatusBadge } from '../components/StatusBadge';
import { ADMIN_DEMO_NOTICE } from '../demo/adminDemoFixtures';

export function AdminLoginPage() {
  const [message, setMessage] = useState('');

  function handleSubmit(event) {
    event.preventDefault();
    event.currentTarget.reset();
    setMessage('DEMO · Autentikasi belum tersedia. Tidak ada kredensial yang diperiksa atau disimpan.');
  }

  return (
    <main className="login-page">
      <section className="card login-card" aria-labelledby="admin-login-title">
        <div className="login-card-header">
          <StatusBadge label="ADM-001 · Login Admin" tone="info" prefix="[DEMO]" />
          <span className="login-brand">OJEK ONLINE <span>ADMIN</span></span>
        </div>

        <div>
          <h1 className="page-title" id="admin-login-title" tabIndex={-1}>Masuk ke Admin</h1>
          <p className="page-subtitle">Pratinjau layar masuk untuk panel Admin.</p>
        </div>

        <form className="login-form" onSubmit={handleSubmit} autoComplete="off">
          <label className="field-group" htmlFor="demo-admin-email">
            <span className="field-label">Email demonstrasi</span>
            <input
              className="field-input"
              id="demo-admin-email"
              type="email"
              autoComplete="off"
              placeholder="Email tidak digunakan"
            />
          </label>
          <label className="field-group" htmlFor="demo-admin-password">
            <span className="field-label">Kata sandi demonstrasi</span>
            <input
              className="field-input"
              id="demo-admin-password"
              type="password"
              autoComplete="off"
              placeholder="Kata sandi tidak digunakan"
            />
          </label>
          <button type="submit" className="btn btn-primary login-submit">Simulasikan tampilan masuk</button>
          {message ? <p className="login-feedback" role="status" aria-live="polite">{message}</p> : null}
        </form>

        <div className="login-demo-note" role="note">
          <strong>DEMO · Autentikasi belum tersedia</strong>
          <p>{ADMIN_DEMO_NOTICE} Isian hanya tampil di browser dan dibersihkan saat tombol digunakan.</p>
        </div>
      </section>
    </main>
  );
}
