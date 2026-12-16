import { Link } from 'react-router-dom';
import { GatedFeatureNotice } from '../components/StateViews';
import { StatusBadge } from '../components/StatusBadge';

export function ManagerLoginPage() {
  return (
    <main className="login-page">
      <section className="card login-card" aria-labelledby="manager-login-title">
        <div className="login-card-header">
          <StatusBadge label="Autentikasi belum tersedia" tone="warning" prefix="[DEMO]" />
          <span className="login-brand">OJEK ONLINE <span>MANAGER</span></span>
        </div>

        <div>
          <h1 className="page-title" id="manager-login-title" tabIndex={-1}>
            Masuk Portal Manajer
          </h1>
          <p className="page-subtitle">
            Halaman ini belum memeriksa kredensial atau membuat sesi Manajer.
          </p>
        </div>

        <GatedFeatureNotice
          gateId="DEMO · autentikasi"
          title="Login belum tersedia"
          statusLabel="TIDAK TERSEDIA"
          description="Jangan masukkan kredensial. Pratinjau ini tidak terhubung ke layanan autentikasi dan tidak memberikan akses terverifikasi."
        />

        <div className="login-preview-actions">
          <Link to="/dashboard" className="btn btn-primary">
            Buka pratinjau lokal Dashboard
          </Link>
          <p className="demo-footnote">
            Tautan ini hanya membuka tampilan lokal DEMO; ini bukan proses login dan tidak membuat sesi.
          </p>
        </div>
      </section>
    </main>
  );
}
