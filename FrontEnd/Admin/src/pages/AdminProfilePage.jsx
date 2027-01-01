import { StatusBadge } from '../components/StatusBadge';
import { useAuth } from '../state/AuthContext';

function getInitials(name) {
  const parts = String(name || '')
    .trim()
    .split(/\s+/)
    .filter(Boolean);
  if (parts.length === 0) return 'AD';
  if (parts.length === 1) return parts[0].slice(0, 2).toUpperCase();
  return `${parts[0][0]}${parts[parts.length - 1][0]}`.toUpperCase();
}

export function AdminProfilePage() {
  const { session } = useAuth();
  const user = session?.user;
  const displayName = user?.name || 'Admin Operasional';

  return (
    <>
      <header className="page-header">
        <div>
          <p className="page-eyebrow">ADM-014 · Sesi backend</p>
          <h1 className="page-title" tabIndex={-1}>Profil &amp; Sesi Admin</h1>
          <p className="page-subtitle">Informasi akun diberikan oleh layanan autentikasi.</p>
        </div>
        <StatusBadge label="Sesi aktif" tone="success" prefix="[Backend]" />
      </header>

      <section className="card profile-card" aria-labelledby="admin-account-title">
        <div className="profile-section-heading">
          <div style={{ flexDirection: 'row', alignItems: 'center', gap: '14px' }}>
            <span className="web-user-avatar" style={{ width: '48px', height: '48px', fontSize: '1rem' }} aria-hidden="true">
              {getInitials(displayName)}
            </span>
            <div>
              <h2 id="admin-account-title">{displayName}</h2>
              <p className="page-subtitle">{user?.role || 'admin'}</p>
            </div>
          </div>
          <StatusBadge label={user?.accountStatus || 'Aktif'} tone="success" />
        </div>

        <dl className="profile-details">
          <div><dt>Nama</dt><dd>{user?.name || 'Tidak tersedia'}</dd></div>
          <div><dt>Email</dt><dd>{user?.email || 'Tidak tersedia'}</dd></div>
          <div><dt>Nomor HP</dt><dd>{user?.phone || 'Tidak tersedia'}</dd></div>
          <div><dt>Peran</dt><dd>{user?.role || 'Tidak tersedia'}</dd></div>
          <div><dt>Status akun</dt><dd>{user?.accountStatus || 'Aktif'}</dd></div>
        </dl>
      </section>

      <section className="card content-section" aria-labelledby="admin-session-title">
        <h2 id="admin-session-title">Sesi</h2>
        <p className="page-subtitle">
          Sesi memakai access token backend dan disimpan selama tab browser aktif. Tombol Keluar mengakhiri sesi.
        </p>
      </section>
    </>
  );
}
