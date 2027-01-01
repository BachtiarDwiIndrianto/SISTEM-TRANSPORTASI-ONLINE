import { useCallback, useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { api } from '../api/client';
import { Breadcrumbs, PageHeader, SectionHeader } from '../components/PagePrimitives';
import { ReadOnlyNotice } from '../components/StateViews';
import { StatusBadge } from '../components/StatusBadge';
import { MANAGER_ROUTES } from '../routes/managerRoutes';
import { createCsvBlob, createSafeCsvFilename } from '../utils/csv.js';

const SERVICE_COLORS = {
  OJEK: { label: 'Ojek', color: '#162B4D' },
  MOBIL: { label: 'Mobil', color: '#B45309' },
  FOOD: { label: 'Makanan', color: '#075985' },
  DELIVERY: { label: 'Kirim', color: '#D97706' },
};

const STATUS_LABELS = {
  CREATED: { label: 'Dibuat (CREATED)', color: '#162B4D' },
  SEARCHING: { label: 'Mencari Driver (SEARCHING)', color: '#075985' },
  ACCEPTED: { label: 'Diterima (ACCEPTED)', color: '#075985' },
  MERCHANT_ACCEPTED: { label: 'Merchant menerima', color: '#075985' },
  PREPARING: { label: 'Disiapkan Merchant', color: '#075985' },
  READY_FOR_PICKUP: { label: 'Siap dijemput', color: '#075985' },
  DRIVER_ASSIGNED: { label: 'Driver ditugaskan', color: '#075985' },
  DRIVER_EN_ROUTE: { label: 'Menuju Jemput (DRIVER_EN_ROUTE)', color: '#075985' },
  DRIVER_ARRIVED: { label: 'Driver Tiba (DRIVER_ARRIVED)', color: '#075985' },
  PICKED_UP: { label: 'Sudah dijemput', color: '#075985' },
  IN_TRANSIT: { label: 'Sedang diantar', color: '#075985' },
  DELIVERED: { label: 'Terkirim (DELIVERED)', color: '#166534' },
  IN_TRIP: { label: 'Dalam Perjalanan (IN_TRIP)', color: '#075985' },
  COMPLETED: { label: 'Selesai (COMPLETED)', color: '#166534' },
  CANCELLED: { label: 'Dibatalkan (CANCELLED)', color: '#8A5A00' },
  NO_DRIVER: { label: 'Tanpa Driver (NO_DRIVER)', color: '#B91C1C' },
  FAILED: { label: 'Gagal (FAILED)', color: '#B91C1C' },
};

const DONUT_CIRCUMFERENCE = 2 * Math.PI * 56;
const money = new Intl.NumberFormat('id-ID', { style: 'currency', currency: 'IDR', maximumFractionDigits: 0 });
const dateInput = (date) => date.toISOString().slice(0, 10);
function utcEndExclusive(date) {
  const next = new Date(`${date}T00:00:00Z`);
  next.setUTCDate(next.getUTCDate() + 1);
  return next.toISOString();
}

export function ManagerDashboardPage() {
  const modules = MANAGER_ROUTES.filter(
    (screen) => screen.inShell && screen.path && screen.path !== '/dashboard'
  );
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [dashboard, setDashboard] = useState(null);
  const today = dateInput(new Date());
  const [fromDate, setFromDate] = useState(today);
  const [toDate, setToDate] = useState(today);

  const loadDashboard = useCallback(async () => {
    if (!fromDate || !toDate || fromDate > toDate) {
      setError('Rentang tanggal tidak valid.');
      return;
    }
    setLoading(true);
    setError('');
    try {
      const params = new URLSearchParams({ from: `${fromDate}T00:00:00Z`, to: utcEndExclusive(toDate) });
      const response = await api.get(`/manager/dashboard?${params}`);
      setDashboard(response?.data ?? null);
    } catch (err) {
      setError(err?.message || 'Gagal memuat ringkasan dashboard manajer.');
    } finally {
      setLoading(false);
    }
  }, [fromDate, toDate]);

  useEffect(() => {
    const timer = window.setTimeout(() => loadDashboard(), 0);
    return () => window.clearTimeout(timer);
  }, [loadDashboard]);

  const byService = dashboard?.byService ?? [];
  const byStatus = dashboard?.byStatus ?? [];
  const serviceTotal = byService.reduce((sum, item) => sum + (item.total || 0), 0);
  const maxStatusTotal = Math.max(1, ...byStatus.map((item) => item.total || 0));

  const exportDashboard = () => {
    if (!dashboard) return;
    const summary = [
      ['Ringkasan', 'Total pesanan', dashboard.totalOrders ?? 0],
      ['Ringkasan', 'Pesanan aktif', dashboard.activeOrders ?? 0],
      ['Ringkasan', 'Pesanan selesai', dashboard.completedToday ?? 0],
      ['Ringkasan', 'Dibatalkan / tanpa Driver', dashboard.unsuccessfulOrders ?? 0],
      ['Pembayaran', 'Bruto Tunai (Rp)', dashboard.grossCash ?? 0],
      ['Pembayaran', 'Tunai lunas (Rp)', dashboard.paidCash ?? 0],
      ['Pembayaran', 'Tunai tertunda (Rp)', dashboard.pendingCash ?? 0],
      ...byStatus.map((item) => ['Status pesanan', STATUS_LABELS[item.status]?.label ?? item.status, item.total ?? 0]),
      ...byService.map((item) => ['Layanan', SERVICE_COLORS[item.serviceCode]?.label ?? item.serviceCode, item.total ?? 0]),
    ];
    const csv = createCsvBlob({
      columns: [
        { key: 'from', label: 'Dari tanggal (UTC)', type: 'text' },
        { key: 'to', label: 'Sampai tanggal (UTC)', type: 'text' },
        { key: 'category', label: 'Kategori', type: 'text' },
        { key: 'metric', label: 'Metrik', type: 'text' },
        { key: 'value', label: 'Jumlah / nilai', type: 'number' },
      ],
      rows: summary.map(([category, metric, value]) => ({
        from: fromDate,
        to: toDate,
        category,
        metric,
        value: Number(value),
      })),
    });
    const url = URL.createObjectURL(csv);
    const anchor = document.createElement('a');
    anchor.href = url;
    anchor.download = createSafeCsvFilename(`dashboard-manajer-${fromDate}-${toDate}`);
    anchor.click();
    window.setTimeout(() => URL.revokeObjectURL(url), 0);
  };

  const donutSegments = byService.reduce((segments, item) => {
    const fraction = serviceTotal > 0 ? (item.total || 0) / serviceTotal : 0;
    const length = fraction * DONUT_CIRCUMFERENCE;
    const currentOffset = segments.reduce((sum, segment) => sum + segment.length, 0);
    const meta = SERVICE_COLORS[item.serviceCode] || { label: item.serviceCode, color: '#4E5661' };
    const percent = serviceTotal > 0 ? Math.round(fraction * 100) : 0;
    return [...segments, {
      ...item,
      label: meta.label,
      color: meta.color,
      length,
      offset: currentOffset,
      percent,
    }];
  }, []);

  return (
    <>
      <Breadcrumbs />
      <PageHeader
        eyebrow="Ringkasan Manajer · Read-Only"
        title="Ringkasan Kinerja Bisnis"
        description="Data agregat non-PII langsung dari backend transaksi."
        actions={(
          <>
            <button
              type="button"
              className="btn btn-secondary btn-pill"
              onClick={loadDashboard}
              disabled={loading}
            >
              {loading ? 'Memuat...' : 'Muat Ulang'}
            </button>
            <button
              type="button"
              className="btn btn-secondary btn-pill"
              onClick={exportDashboard}
              disabled={loading || Boolean(error) || !dashboard}
            >
              Unduh CSV
            </button>
          </>
        )}
      />

      <section className="card" aria-label="Filter rentang dashboard">
        <form className="stitch-filter-bar" onSubmit={(event) => { event.preventDefault(); loadDashboard(); }}>
          <label className="field-group" htmlFor="dashboard-from"><span className="field-label">Dari tanggal</span><input id="dashboard-from" className="field-input" type="date" value={fromDate} onChange={(event) => setFromDate(event.target.value)} /></label>
          <label className="field-group" htmlFor="dashboard-to"><span className="field-label">Sampai tanggal</span><input id="dashboard-to" className="field-input" type="date" value={toDate} onChange={(event) => setToDate(event.target.value)} /></label>
          <button className="btn btn-primary btn-pill" type="submit" disabled={loading}>{loading ? 'Memuat...' : 'Terapkan Filter'}</button>
        </form>
      </section>

      <ReadOnlyNotice
        title="Pendapatan mengikuti settlement"
        description="Komisi 15% dan bagian Driver 85% hanya dihitung dari pesanan yang selesai dan pembayarannya lunas."
      />

      {loading && !dashboard ? (
        <section className="state-card" role="status">
          <StatusBadge label="Memuat data" tone="info" />
          <h2>Memuat ringkasan agregat manajer</h2>
          <p>Menghubungi endpoint /manager/dashboard.</p>
        </section>
      ) : null}

      {error ? (
        <section className="state-card state-error" role="alert">
          <StatusBadge label="Gagal memuat" tone="error" />
          <h2>Ringkasan manajer gagal dimuat</h2>
          <p>{error}</p>
          <button type="button" className="btn btn-primary" onClick={loadDashboard}>
            Coba Lagi
          </button>
        </section>
      ) : null}

      {dashboard ? (
        <>
          <section className="stitch-mgr-kpi-grid" aria-label="Statistik agregat manajer">
            <article className="stitch-kpi-card">
              <span className="stitch-kpi-label">Total Pesanan</span>
              <span className="stitch-kpi-value is-primary tabular-nums">
                {dashboard.totalOrders ?? 0}
              </span>
              <span className="stitch-kpi-foot">Akumulasi seluruh status pada periode</span>
            </article>

            <article className="stitch-kpi-card">
              <span className="stitch-kpi-label">Pesanan Aktif</span>
              <span className="stitch-kpi-value is-info tabular-nums">
                {dashboard.activeOrders ?? 0}
              </span>
              <span className="stitch-kpi-foot">Status aktif dari pesanan periode</span>
            </article>

            <article className="stitch-kpi-card">
              <span className="stitch-kpi-label">Selesai pada Periode</span>
              <span className="stitch-kpi-value tabular-nums">
                {dashboard.completedToday ?? 0}
              </span>
              <span className="stitch-kpi-foot">Status COMPLETED pada rentang tanggal</span>
            </article>

            <article className="stitch-kpi-card"><span className="stitch-kpi-label">Bruto Tunai</span><span className="stitch-kpi-value is-primary">{money.format(dashboard.grossCash ?? 0)}</span><span className="stitch-kpi-foot">Tunai lunas {money.format(dashboard.paidCash ?? 0)} · tertunda {money.format(dashboard.pendingCash ?? 0)}</span></article>
            <article className="stitch-kpi-card"><span className="stitch-kpi-label">Dibatalkan / Tanpa Driver</span><span className="stitch-kpi-value is-warning tabular-nums">{dashboard.unsuccessfulOrders ?? 0}</span><span className="stitch-kpi-foot">Pada rentang tanggal yang dipilih</span></article>
          </section>

          <section className="stitch-charts-grid" aria-label="Grafik analitik agregat">
            <article className="stitch-panel-card">
              <div>
                <h2 style={{ fontSize: '1.0625rem' }}>
                  Bagaimana distribusi layanan pada pesanan?
                </h2>
                <p className="page-subtitle">
                  Proporsi pesanan per layanan pada backend yang dipilih
                </p>
              </div>

              {serviceTotal === 0 ? (
                <p className="page-subtitle">
                  Belum ada pesanan untuk ditampilkan pada distribusi layanan.
                </p>
              ) : (
                <div className="stitch-donut-layout">
                  <svg
                    width="160"
                    height="160"
                    viewBox="0 0 160 160"
                    style={{ flexShrink: 0 }}
                    role="img"
                    aria-label={`Grafik donat distribusi layanan dari total ${serviceTotal} pesanan`}
                  >
                    <circle
                      cx="80"
                      cy="80"
                      r="56"
                      fill="none"
                      stroke="#E5E1D8"
                      strokeWidth="22"
                    />
                    {donutSegments.map((seg) => (
                      <circle
                        key={seg.serviceCode}
                        cx="80"
                        cy="80"
                        r="56"
                        fill="none"
                        stroke={seg.color}
                        strokeWidth="22"
                        strokeDasharray={`${seg.length} ${DONUT_CIRCUMFERENCE}`}
                        strokeDashoffset={-seg.offset}
                        transform="rotate(-90 80 80)"
                      />
                    ))}
                    <text
                      x="80"
                      y="76"
                      textAnchor="middle"
                      style={{ fontFamily: 'var(--font-display)', fontSize: '18px', fontWeight: 700, fill: '#1E242B' }}
                    >
                      {serviceTotal}
                    </text>
                    <text
                      x="80"
                      y="94"
                      textAnchor="middle"
                      style={{ fontFamily: 'var(--font-sans)', fontSize: '12px', fill: '#4E5661' }}
                    >
                      Pesanan
                    </text>
                  </svg>

                  <div className="stitch-legend-list">
                    {donutSegments.map((seg) => (
                      <div className="stitch-legend-row" key={seg.serviceCode}>
                        <span style={{ display: 'inline-flex', alignItems: 'center', gap: '8px' }}>
                          <span
                            className="stitch-legend-swatch"
                            style={{ backgroundColor: seg.color }}
                            aria-hidden="true"
                          />
                          <span>{seg.label}</span>
                        </span>
                        <strong className="tabular-nums">
                          {seg.total} ({seg.percent}%)
                        </strong>
                      </div>
                    ))}
                  </div>
                </div>
              )}
            </article>

            <article className="stitch-panel-card">
              <div>
                <h2 style={{ fontSize: '1.0625rem' }}>
                  Bagaimana hasil akhir dan status pesanan?
                </h2>
                <p className="page-subtitle">
                  Perbandingan jumlah pesanan berdasarkan status
                </p>
              </div>

              {byStatus.length === 0 ? (
                <p className="page-subtitle">
                  Belum ada data status pesanan dari backend.
                </p>
              ) : (
                <div className="stitch-bars-list">
                  {byStatus.map((row) => {
                    const meta = STATUS_LABELS[row.status] || {
                      label: row.status,
                      color: '#162B4D',
                    };
                    const widthPct = Math.max(4, Math.round(((row.total || 0) / maxStatusTotal) * 100));
                    return (
                      <div className="stitch-bar-item" key={row.status}>
                        <div className="stitch-bar-header">
                          <span>{meta.label}</span>
                          <strong className="tabular-nums">{row.total}</strong>
                        </div>
                        <div className="stitch-bar-track" aria-hidden="true">
                          <div
                            className="stitch-bar-fill"
                            style={{ width: `${widthPct}%`, backgroundColor: meta.color }}
                          />
                        </div>
                      </div>
                    );
                  })}
                </div>
              )}

              <div className="stitch-note-box">
                Pesanan berstatus selesai hanya masuk perhitungan pendapatan setelah pembayaran tercatat lunas.
              </div>
            </article>
          </section>
        </>
      ) : null}

      <section className="content-section" aria-labelledby="manager-modules-title">
        <SectionHeader title="Halaman Manajer" titleId="manager-modules-title" />
        <nav className="monitoring-quick-links" aria-label="Halaman Manajer">
          {modules.map((screen) => (
            <Link className="btn btn-secondary btn-pill" to={screen.path} key={screen.code}>
              {screen.navLabel}
            </Link>
          ))}
        </nav>
      </section>
    </>
  );
}
