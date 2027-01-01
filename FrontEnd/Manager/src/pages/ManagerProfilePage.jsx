import { Breadcrumbs, PageHeader, SectionHeader } from '../components/PagePrimitives';
import { StatusBadge } from '../components/StatusBadge';
import { useAuth } from '../state/AuthContext';

function getInitials(name) {
  const parts = String(name || '')
    .trim()
    .split(/\s+/)
    .filter(Boolean);
  if (parts.length === 0) return 'MG';
  if (parts.length === 1) return parts[0].slice(0, 2).toUpperCase();
  return `${parts[0][0]}${parts[parts.length - 1][0]}`.toUpperCase();
}

export function ManagerProfilePage() {
  const { session } = useAuth();
  const user = session?.user;
  const displayName = user?.name || 'Manajer Bisnis';

  return (
    <>
      <Breadcrumbs items={[{ label: 'Profil & Sesi Manajer' }]} />
      <PageHeader
        eyebrow="MGR-009 · Sesi backend"
        title="Profil & Sesi Manajer"
        description="Identitas ini berasal dari sesi autentikasi backend."
        actions={<StatusBadge label="Read-only" tone="info" />}
      />
      <section className="card content-section" aria-labelledby="manager-account-title">
        <div style={{ display: 'flex', alignItems: 'center', gap: '14px', marginBottom: '12px' }}>
          <span
            className="web-user-avatar"
            style={{ width: '48px', height: '48px', fontSize: '1rem' }}
            aria-hidden="true"
          >
            {getInitials(displayName)}
          </span>
          <div>
            <SectionHeader title={displayName} titleId="manager-account-title" />
            <p className="page-subtitle">{user?.role || 'manager'}</p>
          </div>
        </div>
        <dl className="profile-details">
          <div><dt>Nama</dt><dd>{user?.name || 'Tidak tersedia'}</dd></div>
          <div><dt>Email</dt><dd>{user?.email || 'Tidak tersedia'}</dd></div>
          <div><dt>Nomor HP</dt><dd>{user?.phone || 'Tidak tersedia'}</dd></div>
          <div><dt>Peran</dt><dd>{user?.role || 'Tidak tersedia'}</dd></div>
          <div><dt>Status akun</dt><dd>{user?.accountStatus || 'Aktif'}</dd></div>
        </dl>
      </section>
      <section className="card content-section" aria-labelledby="manager-session-title">
        <SectionHeader title="Sesi" titleId="manager-session-title" />
        <p className="page-subtitle">
          Sesi aktif tersimpan di session storage. Gunakan tombol Keluar untuk mencabut sesi pada backend.
        </p>
      </section>
    </>
  );
}
