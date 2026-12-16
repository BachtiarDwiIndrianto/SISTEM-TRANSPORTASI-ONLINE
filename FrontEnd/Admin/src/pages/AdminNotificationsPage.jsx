import { useMemo, useState } from 'react';
import { EmptyState, NoResultsState } from '../components/StateViews';
import { StatusBadge } from '../components/StatusBadge';
import { ADMIN_DEMO_NOTIFICATIONS } from '../demo/adminDemoFixtures';

export function AdminNotificationsPage() {
  const [notifications, setNotifications] = useState(() =>
    ADMIN_DEMO_NOTIFICATIONS.map((item) => ({ ...item }))
  );
  const [category, setCategory] = useState('Semua kategori');
  const [readState, setReadState] = useState('Semua status');
  const categories = [...new Set(ADMIN_DEMO_NOTIFICATIONS.map((item) => item.category))];
  const filtered = useMemo(() => notifications.filter((item) => {
    const matchesCategory = category === 'Semua kategori' || item.category === category;
    const matchesRead = readState === 'Semua status'
      || (readState === 'Belum dibaca' && !item.read)
      || (readState === 'Sudah dibaca' && item.read);
    return matchesCategory && matchesRead;
  }), [category, notifications, readState]);

  function markRead(id) {
    setNotifications((current) => current.map((item) =>
      item.id === id ? { ...item, read: true } : item
    ));
  }

  return (
    <>
      <header className="page-header">
        <div>
          <div className="demo-screen-label">
            <StatusBadge label="Daftar fixture lokal" tone="warning" prefix="[DEMO]" />
            <span>ADM-13 · ADM-013</span>
          </div>
          <h1 className="page-title" tabIndex={-1}>Notifikasi Admin</h1>
          <p className="page-subtitle">Contoh pemberitahuan lokal. Tidak ada push notification atau koneksi eksternal.</p>
        </div>
      </header>

      <section className="card notification-filters" aria-labelledby="notification-filter-title">
        <div>
          <h2 id="notification-filter-title">Filter tampilan</h2>
          <p className="page-subtitle">DEMO · Filter hanya mengubah daftar yang terlihat.</p>
        </div>
        <label className="field-group" htmlFor="notification-category">
          <span className="field-label">Kategori</span>
          <select id="notification-category" className="field-select" value={category} onChange={(event) => setCategory(event.target.value)}>
            <option>Semua kategori</option>
            {categories.map((item) => <option key={item}>{item}</option>)}
          </select>
        </label>
        <label className="field-group" htmlFor="notification-read-state">
          <span className="field-label">Status baca</span>
          <select id="notification-read-state" className="field-select" value={readState} onChange={(event) => setReadState(event.target.value)}>
            <option>Semua status</option>
            <option>Belum dibaca</option>
            <option>Sudah dibaca</option>
          </select>
        </label>
      </section>

      {ADMIN_DEMO_NOTIFICATIONS.length === 0 ? (
        <EmptyState title="DEMO · Belum ada fixture notifikasi" description="Sumber fixture lokal tidak berisi notifikasi." />
      ) : filtered.length === 0 ? (
        <NoResultsState query={`${category}, ${readState}`} onReset={() => { setCategory('Semua kategori'); setReadState('Semua status'); }} />
      ) : (
        <section className="notification-list" aria-label="Daftar notifikasi DEMO" aria-live="polite">
          {filtered.map((item) => (
            <article className={`card notification-item ${item.read ? 'is-read' : 'is-unread'}`} key={item.id}>
              <div className="notification-main">
                <div className="notification-meta">
                  <StatusBadge label={item.category} tone="info" prefix="[DEMO]" />
                  <StatusBadge label={item.read ? 'Sudah dibaca' : 'Belum dibaca'} tone={item.read ? 'neutral' : 'warning'} prefix="[DEMO]" />
                  <span className="notification-time">{item.relativeTime}</span>
                </div>
                <h2>{item.title}</h2>
                <p>{item.message}</p>
              </div>
              {!item.read ? (
                <button className="btn btn-secondary notification-action" type="button" onClick={() => markRead(item.id)}>
                  Tandai dibaca · DEMO
                </button>
              ) : <span className="notification-local-state">Status lokal · DEMO</span>}
            </article>
          ))}
        </section>
      )}
      <p className="demo-footnote">DEMO · Status baca hanya tersimpan pada state halaman ini dan kembali ke fixture saat halaman dimuat ulang.</p>
    </>
  );
}
