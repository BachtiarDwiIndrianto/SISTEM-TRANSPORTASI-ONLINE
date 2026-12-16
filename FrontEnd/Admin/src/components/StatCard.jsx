import { StatusBadge } from './StatusBadge';

export function StatCard({ label, value, statusLabel, tone = 'neutral' }) {
  return (
    <article className="card" style={{ display: 'flex', flexDirection: 'column', gap: '8px' }}>
      <p className="page-subtitle" style={{ marginTop: 0 }}>
        {label}
      </p>
      <p className="tabular-nums" style={{ fontSize: '1.375rem', fontWeight: 700 }}>
        {value ?? 'Belum tersedia'}
      </p>
      {statusLabel ? (
        <div>
          <StatusBadge label={statusLabel} tone={tone} />
        </div>
      ) : null}
    </article>
  );
}
