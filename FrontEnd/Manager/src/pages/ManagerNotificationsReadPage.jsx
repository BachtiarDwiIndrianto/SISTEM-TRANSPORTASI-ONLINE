import { useCallback, useEffect, useState } from 'react';
import { api } from '../api/client';
import { DataTable } from '../components/DataTable';
import { Breadcrumbs, PageHeader } from '../components/PagePrimitives';
import { ReadOnlyNotice } from '../components/StateViews';
import { StatusBadge } from '../components/StatusBadge';

const formatDate = (value) => value
  ? new Intl.DateTimeFormat('id-ID', { dateStyle: 'medium', timeStyle: 'short' }).format(new Date(value))
  : '—';

export function ManagerNotificationsReadPage() {
  const [items, setItems] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [isLocalSimulation, setIsLocalSimulation] = useState(false);
  const [markingId, setMarkingId] = useState(null);

  const load = useCallback(async () => {
    setLoading(true);
    setError('');
    try {
      const response = await api.get('/manager/notifications?limit=50');
      setItems(Array.isArray(response?.data) ? response.data : []);
      setIsLocalSimulation(response?.meta?.simulationMode === true);
    } catch (requestError) {
      setError(requestError?.message || 'Gagal memuat notifikasi.');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    const timer = window.setTimeout(load, 0);
    return () => window.clearTimeout(timer);
  }, [load]);

  const markRead = async (id) => {
    setMarkingId(id);
    setError('');
    try {
      const response = await api.post(
        `/manager/notifications/${encodeURIComponent(id)}/read`,
        {},
      );
      const readAt = response?.data?.readAt;
      if (!readAt) throw new Error('Server tidak mengonfirmasi status baca.');
      setItems((current) => current.map((item) => (
        item.id === id ? { ...item, readAt } : item
      )));
    } catch (requestError) {
      setError(requestError?.message || 'Status notifikasi gagal diperbarui.');
    } finally {
      setMarkingId(null);
    }
  };

  const columns = [
    { key: 'title', label: 'Notifikasi' },
    { key: 'body', label: 'Detail' },
    { key: 'createdAt', label: 'Waktu', render: (item) => formatDate(item.createdAt) },
    {
      key: 'readAt',
      label: 'Status',
      render: (item) => <StatusBadge
        label={item.readAt ? 'Dibaca' : 'Baru'}
        tone={item.readAt ? 'neutral' : 'info'}
      />,
    },
    {
      key: 'action',
      label: 'Aksi',
      render: (item) => !isLocalSimulation || item.readAt
        ? '—'
        : <button
            className="btn btn-secondary btn-pill"
            type="button"
            disabled={markingId === item.id}
            aria-label={`Tandai notifikasi ${item.title} sebagai dibaca`}
            onClick={() => markRead(item.id)}
          >
            {markingId === item.id ? 'Menyimpan…' : 'Tandai dibaca'}
          </button>,
    },
  ];

  return <>
    <Breadcrumbs items={[{ label: 'Notifikasi Manajer' }]} />
    <PageHeader
      eyebrow="MGR-008 · Sistem"
      title="Notifikasi Manajer"
      description="Pemberitahuan yang dialamatkan ke akun Manajer saat ini."
      actions={<button
        className="btn btn-secondary btn-pill"
        type="button"
        onClick={load}
        disabled={loading}
      >{loading ? 'Memuat…' : 'Muat ulang'}</button>}
    />
    <ReadOnlyNotice
      title={isLocalSimulation ? 'Data operasional tetap baca-saja' : 'Notifikasi baca-saja'}
      description={isLocalSimulation
        ? 'Anda dapat mengubah status baca untuk notifikasi akun ini. Informasi pesanan, Pelanggan, dan operasi tidak berubah.'
        : 'Status notifikasi tidak dapat diubah pada sesi ini.'}
    />
    {error ? <section className="state-card state-error" role="alert"><p>{error}</p></section> : null}
    {loading
      ? <section className="state-card" role="status"><h2>Memuat notifikasi</h2></section>
      : <section className="card">
          <DataTable
            caption="Daftar notifikasi Manajer"
            columns={columns}
            rows={items}
            emptyMessage="Belum ada notifikasi untuk akun Manajer ini."
          />
        </section>}
  </>;
}
