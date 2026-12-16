import { StatusBadge } from './StatusBadge';

function DemoStateFrame({ kind, label, title, description, actionLabel, onAction, children }) {
  return (
    <section
      className={`state-card state-${kind}`}
      aria-labelledby={`demo-state-${kind}-title`}
      role={kind === 'error' || kind === 'forbidden' ? 'alert' : 'status'}
      aria-live={kind === 'error' || kind === 'forbidden' ? 'assertive' : 'polite'}
    >
      <div className="state-heading">
        <StatusBadge label={label} tone={kind === 'error' || kind === 'forbidden' ? 'error' : 'warning'} prefix="[DEMO]" />
        <h2 id={`demo-state-${kind}-title`}>{title}</h2>
      </div>
      {description ? <p>{description}</p> : null}
      {children}
      {actionLabel && onAction ? (
        <div>
          <button type="button" className="btn btn-secondary" onClick={onAction}>
            {actionLabel}
          </button>
        </div>
      ) : null}
    </section>
  );
}

export function LoadingSkeleton({ message = 'DEMO · Memuat fixture lokal...' }) {
  return (
    <section
      className="state-card state-loading"
      role="status"
      aria-busy="true"
      aria-live="polite"
      aria-labelledby="demo-state-loading-title"
    >
      <div className="state-heading">
        <StatusBadge label="Memuat lokal" tone="info" prefix="[DEMO]" />
        <h2 id="demo-state-loading-title">Memuat pratinjau</h2>
      </div>
      <p>{message}</p>
      <div className="skeleton-line" style={{ width: '40%' }} />
      <div className="skeleton-line" style={{ width: '85%' }} />
      <div className="skeleton-line" style={{ width: '65%' }} />
    </section>
  );
}

export function EmptyState({ title = 'Tidak ada data', description, actionLabel, onAction }) {
  return (
    <DemoStateFrame
      kind="empty"
      label="Kosong"
      title={title}
      description={description}
      actionLabel={actionLabel}
      onAction={onAction}
    />
  );
}

export function NoResultsState({ query, onReset }) {
  return (
    <DemoStateFrame
      kind="no-results"
      label="Tidak ditemukan"
      title="Tidak ada hasil pencarian"
      description={
        query
          ? `Tidak ada metadata DEMO yang cocok dengan “${query}”. Ini berbeda dari data kosong: pencarian aktif tidak menemukan kecocokan.`
          : 'Simulasi DEMO ini menampilkan hasil pencarian kosong. Tidak ada request atau data operasional.'
      }
      actionLabel={onReset ? 'DEMO · Reset pencarian' : undefined}
      onAction={onReset}
    />
  );
}

export function ErrorBanner({
  title = 'Simulasi error lokal',
  message = 'DEMO · State error antarmuka; tidak ada request jaringan.',
  onRetry,
}) {
  return (
    <DemoStateFrame
      kind="error"
      label="Error lokal"
      title={title}
      description={message}
      actionLabel={onRetry ? 'DEMO · Tampilkan state sukses lokal' : undefined}
      onAction={onRetry}
    />
  );
}

export function OfflineStaleState({ onRetry }) {
  return (
    <DemoStateFrame
      kind="offline"
      label="Offline / stale"
      title="Pratinjau offline DEMO"
      description="State ini hanya simulasi lokal. Tidak ada koneksi server atau data terakhir yang sebenarnya; informasi operasional tidak tersedia."
      actionLabel={onRetry ? 'DEMO · Kembali ke state sukses lokal' : undefined}
      onAction={onRetry}
    />
  );
}

export function ForbiddenState() {
  return (
    <DemoStateFrame
      kind="forbidden"
      label="Akses ditolak (simulasi)"
      title="DEMO · Akses tidak tersedia"
      description="Contoh state forbidden antarmuka. Tidak ada pemeriksaan identitas, sesi, role, atau permission sungguhan."
    />
  );
}

export function GatedNotice({ gateId, title, description }) {
  return (
    <DemoStateFrame
      kind="gated"
      label={`Gate · ${gateId}`}
      title={title}
      description={description}
    />
  );
}

export function DemoSuccessState() {
  return (
    <DemoStateFrame
      kind="success"
      label="Sukses lokal"
      title="DEMO · State antarmuka siap"
      description="Pratinjau lokal berhasil ditampilkan. Tidak ada transaksi, autentikasi, atau perubahan data operasional yang dilakukan."
    />
  );
}

export function OfflineStrip({
  message = 'DEMO · Simulasi offline antarmuka. Tidak ada koneksi server.',
}) {
  return (
    <div className="offline-strip" role="status" aria-live="polite">
      {message}
    </div>
  );
}
