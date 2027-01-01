import { StatusBadge } from '../components/StatusBadge';

export function AdminNotificationsPage() {
  return (
    <>
      <header className="page-header">
        <div>
          <p className="page-eyebrow">ADM-013 · Notifikasi</p>
          <h1 className="page-title" tabIndex={-1}>Notifikasi Admin</h1>
          <p className="page-subtitle">Daftar notifikasi diminta dari backend untuk sesi Admin ini.</p>
        </div>
      </header>
      <section className="state-card state-gated" role="status">
        <StatusBadge label="Menunggu layanan backend" tone="warning" prefix="[API]" />
        <h2>Notifikasi belum tersedia</h2>
        <p>Endpoint notifikasi saat ini masih mengikuti gate TD-18 dan TD-16. Tidak ada notifikasi contoh yang ditampilkan.</p>
      </section>
    </>
  );
}
