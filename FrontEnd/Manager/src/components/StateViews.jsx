import { StatusBadge } from './StatusBadge';

export function NotFoundState({ title = 'Halaman tidak ditemukan', description = 'Rute ini tidak terdaftar pada portal Manager.', children }) {
  return (
    <section className="state-card" aria-labelledby="not-found-title">
      <h1 className="page-title" id="not-found-title" tabIndex={-1}>{title}</h1>
      <p>{description}</p>
      {children}
    </section>
  );
}

export function ReadOnlyNotice({ title = 'Akses hanya baca', description }) {
  return (
    <section className="state-card state-read-only" aria-label="Pemberitahuan akses hanya baca">
      <StatusBadge label="Tidak ada perubahan data bisnis" tone="info" prefix="[Read-only]" />
      {title ? <h2>{title}</h2> : null}
      {description ? <p>{description}</p> : null}
    </section>
  );
}

export function GatedFeatureNotice({ gateId, title, description, statusLabel = 'BELUM DITETAPKAN' }) {
  return (
    <section className="state-card state-gated" aria-label={`Fitur belum tersedia: ${gateId}`}>
      <StatusBadge label={`${statusLabel} (${gateId})`} tone="warning" prefix="[Gate]" />
      <h2>{title}</h2>
      <p>{description}</p>
    </section>
  );
}
