import { useState } from 'react';
import { GatedNotice } from '../components/StateViews';
import { StatusBadge } from '../components/StatusBadge';
import { ADMIN_DEMO_PROFILE } from '../demo/adminDemoFixtures';

export function AdminProfilePage() {
  const [compactDensity, setCompactDensity] = useState(false);
  const [showReadNotifications, setShowReadNotifications] = useState(true);

  return (
    <>
      <header className="page-header">
        <div>
          <div className="demo-screen-label">
            <StatusBadge label="Profil contoh" tone="warning" prefix="[DEMO]" />
            <span>ADM-14 · ADM-014</span>
          </div>
          <h1 className="page-title" tabIndex={-1}>Profil &amp; Sesi Admin</h1>
          <p className="page-subtitle">Informasi akun demonstrasi dan preferensi tampilan lokal.</p>
        </div>
      </header>

      <section className="profile-layout" aria-label="Informasi profil dan sesi DEMO">
        <article className="card profile-card" aria-labelledby="profile-account-title">
          <div className="profile-section-heading">
            <div>
              <p className="profile-kicker">DEMO · Akun</p>
              <h2 id="profile-account-title">Informasi akun</h2>
            </div>
            <StatusBadge label={ADMIN_DEMO_PROFILE.accountStatus} tone="warning" prefix="[DEMO]" />
          </div>
          <dl className="profile-details">
            <div><dt>Nama tampilan</dt><dd>{ADMIN_DEMO_PROFILE.displayName}</dd></div>
            <div><dt>Email</dt><dd>{ADMIN_DEMO_PROFILE.email}</dd></div>
            <div><dt>Peran pada contoh ini</dt><dd>{ADMIN_DEMO_PROFILE.role}</dd></div>
          </dl>
          <p className="demo-footnote">Nilai di atas adalah fixture demonstrasi, bukan profil pengguna.</p>
        </article>

        <article className="card profile-card" aria-labelledby="profile-preferences-title">
          <div className="profile-section-heading">
            <div>
              <p className="profile-kicker">DEMO · Lokal</p>
              <h2 id="profile-preferences-title">Preferensi tampilan</h2>
            </div>
            <StatusBadge label="State halaman" tone="info" prefix="[DEMO]" />
          </div>
          <label className="preference-row" htmlFor="compact-density">
            <span><strong>Kepadatan ringkas</strong><small>Contoh pilihan tampilan, tidak disimpan.</small></span>
            <input id="compact-density" type="checkbox" checked={compactDensity} onChange={(event) => setCompactDensity(event.target.checked)} />
          </label>
          <label className="preference-row" htmlFor="show-read-notifications">
            <span><strong>Tampilkan notifikasi terbaca</strong><small>Preferensi lokal demonstrasi.</small></span>
            <input id="show-read-notifications" type="checkbox" checked={showReadNotifications} onChange={(event) => setShowReadNotifications(event.target.checked)} />
          </label>
          <p className="profile-preference-state" role="status" aria-live="polite">
            DEMO · Kepadatan {compactDensity ? 'ringkas' : 'standar'}; notifikasi terbaca {showReadNotifications ? 'ditampilkan' : 'disembunyikan'} pada preferensi contoh.
          </p>
        </article>

        <article className="card profile-card" aria-labelledby="profile-session-title">
          <div className="profile-section-heading">
            <div>
              <p className="profile-kicker">DEMO · Sesi</p>
              <h2 id="profile-session-title">Informasi sesi</h2>
            </div>
            <StatusBadge label="Tidak aktif" tone="neutral" prefix="[DEMO]" />
          </div>
          <dl className="profile-details">
            <div><dt>Status</dt><dd>{ADMIN_DEMO_PROFILE.sessionStatus}</dd></div>
            <div><dt>Penyimpanan sesi</dt><dd>Tidak digunakan pada pratinjau ini</dd></div>
            <div><dt>Keamanan akun</dt><dd>Belum tersedia</dd></div>
          </dl>
          <p className="demo-footnote">Tidak tersedia login sungguhan, logout autentikasi, atau manajemen sesi.</p>
        </article>
      </section>

      <GatedNotice
        gateId="DEMO · keamanan akun & RBAC"
        title="Keamanan akun dan RBAC belum tersedia"
        description="Halaman ini tidak mengubah profil, kata sandi, role, permission, atau sesi. Semua preferensi hanya state UI sementara."
      />
    </>
  );
}
