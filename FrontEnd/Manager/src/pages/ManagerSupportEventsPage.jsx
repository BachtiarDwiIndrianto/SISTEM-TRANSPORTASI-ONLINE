import { useCallback, useEffect, useState } from 'react';
import { api } from '../api/client';
import { DataTable } from '../components/DataTable';
import { Breadcrumbs, PageHeader, SummaryCard } from '../components/PagePrimitives';
import { ReadOnlyNotice } from '../components/StateViews';
import { StatusBadge } from '../components/StatusBadge';

const statusLabels = {
  OPEN: 'Terbuka',
  ACKNOWLEDGED: 'Ditangani',
  IN_PROGRESS: 'Diproses',
  RESOLVED: 'Selesai',
  CLOSED: 'Ditutup',
  REJECTED: 'Ditolak',
  CANCELLED: 'Dibatalkan',
};

const stamp = (value) => value
  ? new Intl.DateTimeFormat('id-ID', { dateStyle: 'medium', timeStyle: 'short' }).format(new Date(value))
  : '—';

export function ManagerSupportEventsPage() {
  const [result, setResult] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const load = useCallback(async () => {
    setLoading(true);
    setError('');
    try {
      const response = await api.get('/manager/support-events?page=1&limit=50');
      setResult(response ?? null);
    } catch (err) {
      setError(err?.message || 'Data keselamatan dan keluhan gagal dimuat.');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    const timer = window.setTimeout(() => load(), 0);
    return () => window.clearTimeout(timer);
  }, [load]);

  const data = result?.data ?? {};
  const totals = result?.meta?.totals ?? {};
  const sosColumns = [
    { key: 'id', label: 'Laporan' , render: (row) => `SOS #${row.id}` },
    { key: 'reporterRole', label: 'Pelapor', render: (row) => row.reporterRole === 'driver' ? 'Driver' : 'Pelanggan' },
    { key: 'publicId', label: 'Pesanan', render: (row) => row.publicId || 'Tanpa pesanan' },
    { key: 'status', label: 'Status', render: (row) => <StatusBadge label={statusLabels[row.status] || row.status} tone={row.status === 'OPEN' ? 'warning' : 'info'} /> },
    { key: 'createdAt', label: 'Diterima', render: (row) => stamp(row.createdAt) },
  ];
  const complaintColumns = [
    { key: 'id', label: 'Tiket', render: (row) => `#${row.id}` },
    { key: 'subject', label: 'Kategori' },
    { key: 'reporterRole', label: 'Pelapor', render: (row) => row.reporterRole === 'driver' ? 'Driver' : 'Pelanggan' },
    { key: 'publicId', label: 'Pesanan', render: (row) => row.publicId || 'Tanpa pesanan' },
    { key: 'status', label: 'Status', render: (row) => <StatusBadge label={statusLabels[row.status] || row.status} tone={row.status === 'OPEN' ? 'warning' : 'info'} /> },
    { key: 'createdAt', label: 'Diterima', render: (row) => stamp(row.createdAt) },
  ];

  return <>
    <Breadcrumbs items={[{ label: 'Keselamatan dan Keluhan' }]} />
    <PageHeader
      eyebrow="MGR-011 · Operasional baca-saja"
      title="Keselamatan dan Keluhan"
      description="Pantau jumlah laporan dan status antrean. Rincian pelapor dan lokasi hanya tersedia bagi Admin yang menangani."
      actions={<button className="btn btn-secondary btn-pill" type="button" onClick={load} disabled={loading}>{loading ? 'Memuat…' : 'Muat Ulang'}</button>}
    />
    <ReadOnlyNotice title="Akses Manajer hanya baca" description="Tindak lanjut laporan dilakukan melalui antrean Admin." />
    {error ? <section className="state-card state-error" role="alert"><h2>Data tidak dapat dimuat</h2><p>{error}</p><button className="btn btn-primary" type="button" onClick={load}>Coba lagi</button></section> : null}
    {loading && !result ? <section className="state-card" role="status"><h2>Memuat laporan operasional</h2></section> : null}
    {result ? <>
      <section className="stitch-mgr-kpi-grid" aria-label="Jumlah laporan aktif">
        <SummaryCard label="SOS terbuka" value={totals.openSosEvents ?? 0} detail={`${totals.sosEvents ?? 0} laporan tercatat`} tone="warning" />
        <SummaryCard label="Keluhan terbuka" value={totals.openComplaints ?? 0} detail={`${totals.complaints ?? 0} tiket tercatat`} />
      </section>
      <section className="card">
        <h2>Laporan SOS terbaru</h2>
        <DataTable caption="Laporan SOS terbaru untuk pemantauan Manajer" columns={sosColumns} rows={data.sosEvents ?? []} emptyMessage="Belum ada laporan SOS." />
      </section>
      <section className="card">
        <h2>Keluhan terbaru</h2>
        <DataTable caption="Keluhan terbaru untuk pemantauan Manajer" columns={complaintColumns} rows={data.complaints ?? []} emptyMessage="Belum ada keluhan." />
      </section>
    </> : null}
  </>;
}
