import { useCallback, useEffect, useState } from 'react';
import { api } from '../api/client';
import {
  BiCompletionRateChart,
  BiFinanceSplitChart,
  BiHeroTrendChart,
  BiServiceMixDonut,
  BiStackedBarChart,
} from '../components/BiCharts';
import { DataTable } from '../components/DataTable';
import { Breadcrumbs, PageHeader } from '../components/PagePrimitives';
import { ReadOnlyNotice } from '../components/StateViews';
import { StatusBadge } from '../components/StatusBadge';

const money = new Intl.NumberFormat('id-ID', { style: 'currency', currency: 'IDR', maximumFractionDigits: 0 });
const integer = new Intl.NumberFormat('id-ID');
const formatDateInput = (date) => date.toISOString().slice(0, 10);

function defaultRange() {
  const now = new Date();
  const past = new Date(now.getTime() - 20 * 24 * 60 * 60 * 1000);
  return { fromDate: formatDateInput(past), toDate: formatDateInput(now) };
}

function formatPeriod(value) {
  if (!value) return 'Tidak tersedia';
  const d = new Date(value);
  if (Number.isNaN(d.getTime())) return String(value);
  return new Intl.DateTimeFormat('id-ID', { dateStyle: 'medium' }).format(d);
}

function formatTimestamp(value) {
  if (!value) return 'Belum ada refresh tercatat';
  const d = new Date(value);
  if (Number.isNaN(d.getTime())) return String(value);
  return new Intl.DateTimeFormat('id-ID', { dateStyle: 'medium', timeStyle: 'short', timeZone: 'UTC' }).format(d) + ' UTC';
}

export function ManagerOperationsAnalyticsPage() {
  const initial = defaultRange();
  const [fromDate, setFromDate] = useState(initial.fromDate);
  const [toDate, setToDate] = useState(initial.toDate);
  const [groupBy, setGroupBy] = useState('day');
  const [serviceCode, setServiceCode] = useState('');
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [rows, setRows] = useState([]);
  const [comparison, setComparison] = useState(null);

  const loadReport = useCallback(async () => {
    const fromIso = `${fromDate}T00:00:00Z`;
    const toIso = `${toDate}T23:59:59Z`;
    if (Date.parse(fromIso) >= Date.parse(toIso)) {
      setError('Tanggal akhir harus lebih besar daripada tanggal awal.');
      return;
    }
    if (Date.parse(toIso) - Date.parse(fromIso) > 21 * 24 * 60 * 60 * 1000) {
      setError('Rentang laporan maksimal 21 hari agar perbandingan periode tetap akurat.');
      return;
    }

    setLoading(true);
    setError('');
    try {
      const params = new URLSearchParams({ from: fromIso, to: toIso, groupBy, limit: '100' });
      if (serviceCode) params.set('serviceCode', serviceCode);
      const response = await api.get(`/manager/reports/transactions?${params.toString()}`);
      setRows(Array.isArray(response?.data) ? response.data : []);
      setComparison(response?.meta?.comparison ?? null);
    } catch (err) {
      setError(err?.message || 'Gagal memuat laporan agregat transaksi.');
    } finally {
      setLoading(false);
    }
  }, [fromDate, toDate, groupBy, serviceCode]);

  useEffect(() => {
    const timer = window.setTimeout(() => { loadReport(); }, 0);
    return () => window.clearTimeout(timer);
  }, [loadReport]);

  const refreshedAt = rows.reduce((latest, row) => {
    const value = row.refreshedAt ? Date.parse(row.refreshedAt) : 0;
    return Math.max(latest, value);
  }, 0);

  return (
    <>
      <Breadcrumbs items={[{ label: 'Business Intelligence' }]} />
      <PageHeader
        eyebrow="MGR-003 · BI dari data warehouse"
        title="Business Intelligence & Performa Perjalanan"
        description="Tren pesanan, pembayaran, dan simulasi komisi dari analytics.v_order_performance. Sumbernya adalah agregat harian tanpa identitas pribadi."
      />

      <ReadOnlyNotice
        title="Agregat warehouse, hanya baca"
        description="Angka komisi 15% dan bagian Driver 85% bersifat ilustratif untuk demonstrasi akademik, bukan settlement pembayaran nyata."
      />

      <section className="card" aria-label="Filter laporan Business Intelligence">
        <form className="stitch-filter-bar" onSubmit={(event) => { event.preventDefault(); loadReport(); }}>
          <label className="field-group" htmlFor="bi-from">
            <span className="field-label">Dari Tanggal</span>
            <input id="bi-from" type="date" className="field-input" value={fromDate} onChange={(event) => setFromDate(event.target.value)} />
          </label>
          <label className="field-group" htmlFor="bi-to">
            <span className="field-label">Sampai Tanggal</span>
            <input id="bi-to" type="date" className="field-input" value={toDate} onChange={(event) => setToDate(event.target.value)} />
          </label>
          <label className="field-group" htmlFor="bi-groupby">
            <span className="field-label">Kelompokkan</span>
            <select id="bi-groupby" className="field-select" value={groupBy} onChange={(event) => setGroupBy(event.target.value)}>
              <option value="day">Harian</option>
              <option value="week">Mingguan</option>
              <option value="month">Bulanan</option>
            </select>
          </label>
          <label className="field-group" htmlFor="bi-service">
            <span className="field-label">Layanan</span>
            <select id="bi-service" className="field-select" value={serviceCode} onChange={(event) => setServiceCode(event.target.value)}>
              <option value="">Semua Layanan</option>
              <option value="OJEK">Ojek</option>
              <option value="MOBIL">Mobil</option>
              <option value="FOOD">Makanan</option>
              <option value="DELIVERY">Kirim Barang</option>
            </select>
          </label>
          <button type="submit" className="btn btn-primary btn-pill" disabled={loading}>
            {loading ? 'Memuat...' : 'Terapkan Filter'}
          </button>
        </form>
        {refreshedAt ? <p className="page-subtitle">Refresh warehouse terakhir: {formatTimestamp(refreshedAt)}</p> : null}
      </section>

      {loading ? (
        <section className="state-card" role="status">
          <StatusBadge label="Memuat data" tone="info" />
          <h2>Memuat agregat warehouse</h2>
          <p>Meminta data dari analytics.v_order_performance untuk rentang yang dipilih.</p>
        </section>
      ) : null}

      {error ? (
        <section className="state-card state-error" role="alert">
          <StatusBadge label="Gagal memuat" tone="error" />
          <h2>Laporan Business Intelligence gagal dimuat</h2>
          <p>{error}</p>
          <button type="button" className="btn btn-primary" onClick={loadReport}>Coba Lagi</button>
        </section>
      ) : null}

      {!loading && !error ? (
        <section className="bi-comparison-section" aria-labelledby="bi-comparison-title">
          <div className="bi-section-heading">
            <h2 id="bi-comparison-title">Perbandingan periode</h2>
            <p>{comparison ? `${comparison.current.from} sampai ${comparison.current.to} dibanding ${comparison.previous.from} sampai ${comparison.previous.to}` : 'Membandingkan rentang terpilih dengan periode sebelumnya yang sama panjang.'}</p>
          </div>
          <div className="bi-comparison-grid">
            {[
              { key: 'orders', title: 'Volume pesanan', format: (value) => integer.format(value) },
              { key: 'companyCommission', title: 'Komisi perusahaan (simulasi)', format: (value) => money.format(value) },
            ].map((metric) => {
              const values = comparison?.[metric.key];
              const rising = Number(values?.change ?? 0) >= 0;
              const changeText = values?.changePercent == null
                ? 'Belum ada pembanding'
                : `${rising ? '+' : ''}${values.changePercent}%`;
              const deltaText = values?.change == null
                ? 'Perubahan belum tersedia'
                : `Perubahan: ${values.change > 0 ? '+' : ''}${metric.format(values.change)}`;
              return <article className="bi-comparison-card" key={metric.key}>
                <div className="bi-comparison-topline">
                  <h3>{metric.title}</h3>
                  <span className={values?.changePercent == null ? 'bi-change is-neutral' : rising ? 'bi-change is-up' : 'bi-change is-down'}>{changeText}</span>
                </div>
                <strong>{metric.format(Number(values?.current ?? 0))}</strong>
                <p>Periode sebelumnya: {metric.format(Number(values?.previous ?? 0))} · {deltaText}</p>
              </article>;
            })}
          </div>
        </section>
      ) : null}

      {!loading && !error ? (
        <section className="bi-visual-stack" aria-label="Visualisasi Business Intelligence dari data warehouse">
          <BiHeroTrendChart rows={rows} />
          <div className="bi-asymmetric-row">
            <BiStackedBarChart rows={rows} />
            <BiServiceMixDonut rows={rows} />
          </div>
          <div className="bi-finance-row">
            <BiFinanceSplitChart rows={rows} />
            <BiCompletionRateChart rows={rows} />
          </div>
        </section>
      ) : null}

      {!loading && !error ? (
        <section className="card" aria-label="Tabel agregat warehouse">
          <DataTable
            caption="Volume pesanan, pembayaran, komisi, dan pendapatan Driver menurut periode dan layanan"
            columns={[
              { key: 'period', label: 'Periode', render: (row) => <span className="tabular-nums">{formatPeriod(row.period)}</span> },
              { key: 'serviceCode', label: 'Layanan', render: (row) => <StatusBadge label={row.serviceName || row.serviceCode || 'Tidak tersedia'} tone="neutral" /> },
              { key: 'total', label: 'Pesanan', numeric: true, render: (row) => <strong className="tabular-nums">{integer.format(row.total ?? 0)}</strong> },
              { key: 'completedPaidOrders', label: 'Selesai & Lunas', numeric: true, render: (row) => <span className="tabular-nums">{integer.format(row.completedPaidOrders ?? 0)}</span> },
              { key: 'paidCash', label: 'Tunai Lunas', numeric: true, render: (row) => <span className="tabular-nums">{money.format(row.paidCash ?? 0)}</span> },
              { key: 'eligibleFare', label: 'Dasar Ongkir', numeric: true, render: (row) => <span className="tabular-nums">{money.format(row.eligibleFare ?? 0)}</span> },
              { key: 'companyCommission', label: 'Komisi (simulasi)', numeric: true, render: (row) => <span className="tabular-nums">{money.format(row.companyCommission ?? 0)}</span> },
              { key: 'driverGrossEarnings', label: 'Pendapatan Kotor Driver', numeric: true, render: (row) => <span className="tabular-nums">{money.format(row.driverGrossEarnings ?? 0)}</span> },
            ]}
            rows={rows}
            emptyMessage="Belum ada transaksi tercatat pada rentang tanggal yang dipilih."
          />
        </section>
      ) : null}
    </>
  );
}
