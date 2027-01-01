import { useCallback, useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { api } from '../api/client';
import { DataTable } from '../components/DataTable';
import { Breadcrumbs, PageHeader, SummaryCard } from '../components/PagePrimitives';
import { ReadOnlyNotice } from '../components/StateViews';
import { StatusBadge } from '../components/StatusBadge';

const integer = new Intl.NumberFormat('id-ID');

function formatTimestamp(value) {
  if (!value) return 'Belum ada refresh tercatat';
  const d = new Date(value);
  if (Number.isNaN(d.getTime())) return String(value);
  return new Intl.DateTimeFormat('id-ID', { dateStyle: 'medium', timeStyle: 'short', timeZone: 'UTC' }).format(d) + ' UTC';
}

export function ManagerWarehousePage() {
  const [overview, setOverview] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const load = useCallback(async () => {
    setLoading(true);
    setError('');
    try {
      const response = await api.get('/manager/warehouse/overview');
      setOverview(response?.data ?? null);
    } catch (err) {
      setError(err?.message || 'Gagal memuat ringkasan data warehouse.');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    const timer = window.setTimeout(() => { load(); }, 0);
    return () => window.clearTimeout(timer);
  }, [load]);

  const fact = overview?.fact ?? {};
  const objects = Array.isArray(overview?.objects) ? overview.objects : [];
  const routines = Array.isArray(overview?.routines) ? overview.routines : [];
  const coverage = fact.earliestDate && fact.latestDate
    ? `${fact.earliestDate} sampai ${fact.latestDate}`
    : 'Belum ada tanggal terisi';

  return (
    <>
      <Breadcrumbs items={[{ label: 'Data Warehouse' }]} />
      <PageHeader
        eyebrow="MGR-013 · Skema analytics"
        title="Data Warehouse Analitik"
        description="Objek, kelengkapan data, dan jadwal refresh skema analytics yang menjadi sumber Business Intelligence."
        actions={<button className="btn btn-secondary btn-pill" type="button" onClick={load} disabled={loading}>{loading ? 'Memuat...' : 'Muat Ulang'}</button>}
      />
      <ReadOnlyNotice
        title="Agregat tanpa identitas pribadi"
        description="Tabel fact hanya menyimpan hitungan harian per layanan dan status order. Tidak ada nama, kontak, atau rincian pesanan Pelanggan maupun Driver."
      />

      {loading ? (
        <section className="state-card" role="status">
          <StatusBadge label="Memuat metadata" tone="info" />
          <h2>Memuat ringkasan warehouse</h2>
          <p>Meminta daftar objek dan isi skema analytics dari backend.</p>
        </section>
      ) : null}

      {error ? (
        <section className="state-card state-error" role="alert">
          <StatusBadge label="Gagal memuat" tone="error" />
          <h2>Ringkasan warehouse gagal dimuat</h2>
          <p>{error}</p>
          <button type="button" className="btn btn-primary" onClick={load}>Coba Lagi</button>
        </section>
      ) : null}

      {!loading && !error && overview ? (
        <>
          <section className="stitch-mgr-kpi-grid" aria-label="Ringkasan fact_order_daily">
            <SummaryCard label="Baris fact harian" value={integer.format(fact.rows ?? 0)} detail="analytics.fact_order_daily" />
            <SummaryCard label="Order teragregasi" value={integer.format(fact.totalOrders ?? 0)} detail="Seluruh status order" tone="info" />
            <SummaryCard label="Cakupan tanggal UTC" value={coverage} detail={`${integer.format(fact.serviceCount ?? 0)} layanan tercatat`} />
            <SummaryCard label="Refresh terakhir" value={formatTimestamp(fact.lastRefreshedAt)} detail="Dijalankan backend saat start dan tiap 1 jam" />
          </section>

          <section className="card" aria-label="Objek skema analytics">
            <div className="section-header">
              <div>
                <h2>Objek skema {overview.schema}</h2>
                <p className="page-subtitle">Dimensi tersedia: {fact.grain || 'Belum tersedia'}. {overview.privacy || ''}</p>
              </div>
              <Link className="btn btn-primary" to="/bi/performance">Buka Business Intelligence</Link>
            </div>
            <DataTable
              caption="Daftar tabel dan view pada skema analytics beserta jumlah barisnya"
              columns={[
                { key: 'name', label: 'Nama Objek', render: (row) => <code>{row.name}</code> },
                { key: 'type', label: 'Jenis', render: (row) => <StatusBadge label={row.type} tone={row.type === 'VIEW' ? 'info' : 'neutral'} /> },
                { key: 'rowCount', label: 'Jumlah Baris', numeric: true, render: (row) => <span className="tabular-nums">{integer.format(row.rowCount ?? 0)}</span> },
              ]}
              rows={objects}
              emptyMessage="Skema analytics belum memiliki objek yang terbaca."
            />
          </section>

          <section className="card" aria-label="Prosedur refresh warehouse">
            <h2>Prosedur ETL</h2>
            <p className="page-subtitle">Backend memanggil refresh untuk hari ini dan 42 hari UTC sebelumnya saat start serta setiap 1 jam selama server berjalan.</p>
            <DataTable
              caption="Routine pada skema analytics"
              columns={[
                { key: 'name', label: 'Nama Prosedur', render: (row) => <code>{row.name}</code> },
                { key: 'type', label: 'Jenis' },
              ]}
              rows={routines}
              emptyMessage="Belum ada prosedur refresh yang terpasang."
            />
          </section>
        </>
      ) : null}
    </>
  );
}
