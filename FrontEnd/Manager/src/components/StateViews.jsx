import { StatusBadge } from './StatusBadge';

export function LoadingState({ title = 'Memuat pratinjau', message = 'Konten lokal sedang disiapkan.' }) {
  return (
    <section className="state-card" aria-busy="true" aria-live="polite">
      <h2>{title}</h2>
      <p>{message}</p>
      <div className="skeleton-line" aria-hidden="true" />
      <div className="skeleton-line skeleton-line-short" aria-hidden="true" />
    </section>
  );
}

export function EmptyState({ title = 'Belum ada konten', description, actionLabel, onAction }) {
  return (
    <section className="state-card" aria-labelledby="empty-state-title">
      <h2 id="empty-state-title">{title}</h2>
      {description ? <p>{description}</p> : null}
      {actionLabel && onAction ? <button type="button" className="btn btn-secondary" onClick={onAction}>{actionLabel}</button> : null}
    </section>
  );
}

export function ErrorState({ title = 'Pratinjau tidak dapat ditampilkan', message = 'Periksa kembali pilihan tampilan lokal.' }) {
  return (
    <section className="state-card state-error" role="alert" aria-labelledby="error-state-title">
      <h2 id="error-state-title">{title}</h2>
      <p>{message}</p>
    </section>
  );
}

export function OfflineState({ message = 'Mode DEMO berjalan lokal. Tidak ada koneksi backend atau data live.' }) {
  return <div className="offline-strip" role="status" aria-live="polite">{message}</div>;
}

export function NotFoundState({ title = 'Halaman tidak ditemukan', description = 'Rute ini tidak terdaftar pada pratinjau Manager.', children }) {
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
      <StatusBadge label="Tidak ada perubahan data bisnis" tone="info" prefix="[Read-Only]" />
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
