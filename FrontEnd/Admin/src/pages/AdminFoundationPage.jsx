import { StatusBadge } from '../components/StatusBadge';

export function AdminFoundationPage({ screen }) {
  return (
    <>
      <header className="page-header">
        <div>
          <p className="page-eyebrow">{screen.matrixAlias} · Admin</p>
          <h1 className="page-title" tabIndex={-1}>{screen.navLabel}</h1>
          <p className="page-subtitle">Halaman ini membutuhkan sumber data backend yang aktif.</p>
        </div>
      </header>
      <section className="state-card state-gated" role="status">
        <StatusBadge label="Endpoint belum tersedia" tone="warning" prefix="[Backend]" />
        <h2>Data tidak tersedia</h2>
        <p>Backend belum menyediakan operasi baca untuk halaman ini. Tidak ada data contoh yang digunakan.</p>
      </section>
    </>
  );
}
