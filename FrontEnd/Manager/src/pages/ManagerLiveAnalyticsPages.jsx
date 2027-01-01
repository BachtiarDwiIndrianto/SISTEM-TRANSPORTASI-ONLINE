import { useCallback, useEffect, useState } from 'react';
import { api } from '../api/client';
import { DataTable } from '../components/DataTable';

const TOP_RANK_BADGE = {
  1: { label: 'Peringkat 1', tone: 'success', prefix: '#1' },
  2: { label: 'Peringkat 2', tone: 'info', prefix: '#2' },
  3: { label: 'Peringkat 3', tone: 'warning', prefix: '#3' },
};

function renderRankCell(rank) {
  const badge = TOP_RANK_BADGE[Number(rank)];
  if (!badge) return rank;
  return <StatusBadge label={badge.label} tone={badge.tone} prefix={badge.prefix} />;
}
import { Breadcrumbs, PageHeader, SummaryCard } from '../components/PagePrimitives';
import { GatedFeatureNotice, ReadOnlyNotice } from '../components/StateViews';
import { StatusBadge } from '../components/StatusBadge';
import { createCsvBlob, createSafeCsvFilename } from '../utils/csv.js';

const money = new Intl.NumberFormat('id-ID', { style: 'currency', currency: 'IDR', maximumFractionDigits: 0 });
const integer = new Intl.NumberFormat('id-ID');
const dateInput = (date) => date.toISOString().slice(0, 10);
const utcStart = (date) => `${date}T00:00:00Z`;
function utcEndExclusive(date) {
  const next = new Date(`${date}T00:00:00Z`);
  next.setUTCDate(next.getUTCDate() + 1);
  return next.toISOString();
}
function initialRange() {
  const now = new Date();
  return { from: dateInput(new Date(now.getTime() - 29 * 86400000)), to: dateInput(now) };
}
const periodLabel = (value) => value ? new Intl.DateTimeFormat('id-ID', { dateStyle: 'medium' }).format(new Date(value)) : '—';

function useReport(endpoint) {
  const initial = initialRange();
  const [from, setFrom] = useState(initial.from);
  const [to, setTo] = useState(initial.to);
  const [groupBy, setGroupBy] = useState('day');
  const [data, setData] = useState(null);
  const [meta, setMeta] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const load = useCallback(async () => {
    if (!from || !to || from > to) { setError('Rentang tanggal tidak valid.'); return; }
    setLoading(true); setError('');
    try {
      const params = new URLSearchParams({ from: utcStart(from), to: utcEndExclusive(to), groupBy, limit: '100' });
      const response = await api.get(`${endpoint}?${params}`);
      setData(response?.data ?? null); setMeta(response?.meta ?? null);
    } catch (err) { setError(err?.message || 'Gagal memuat data laporan.'); }
    finally { setLoading(false); }
  }, [endpoint, from, to, groupBy]);
  useEffect(() => { const timer = window.setTimeout(() => load(), 0); return () => window.clearTimeout(timer); }, [load]);
  const filters = <form className="stitch-filter-bar" onSubmit={(event) => { event.preventDefault(); load(); }}>
    <label className="field-group" htmlFor={`${endpoint}-from`}><span className="field-label">Dari tanggal</span><input id={`${endpoint}-from`} className="field-input" type="date" value={from} onChange={(e) => setFrom(e.target.value)} /></label>
    <label className="field-group" htmlFor={`${endpoint}-to`}><span className="field-label">Sampai tanggal</span><input id={`${endpoint}-to`} className="field-input" type="date" value={to} onChange={(e) => setTo(e.target.value)} /></label>
    <label className="field-group" htmlFor={`${endpoint}-group`}><span className="field-label">Kelompokkan</span><select id={`${endpoint}-group`} className="field-select" value={groupBy} onChange={(e) => setGroupBy(e.target.value)}><option value="day">Harian</option><option value="week">Mingguan</option><option value="month">Bulanan</option></select></label>
    <button className="btn btn-primary btn-pill" type="submit" disabled={loading}>Terapkan Filter</button>
  </form>;
  return { from, to, data, meta, loading, error, load, filters };
}

function ReportFrame({ code, title, description, report, children, notice }) {
  return <>
    <Breadcrumbs items={[{ label: title }]} />
    <PageHeader eyebrow={`${code} · Laporan read-only`} title={title} description={description} actions={<button className="btn btn-secondary btn-pill" type="button" onClick={report.load} disabled={report.loading}>{report.loading ? 'Memuat…' : 'Muat Ulang'}</button>} />
    <ReadOnlyNotice title="Akses Manajer hanya baca" description="Angka berasal dari agregasi backend. Halaman ini tidak menampilkan identitas pelanggan." />
    {notice}
    <section className="card" aria-label="Filter rentang laporan">{report.filters}</section>
    {report.error ? <section className="state-card state-error" role="alert"><h2>Data gagal dimuat</h2><p>{report.error}</p><button className="btn btn-primary" type="button" onClick={report.load}>Coba Lagi</button></section> : null}
    {report.loading && !report.data ? <section className="state-card" role="status"><h2>Memuat data backend</h2></section> : null}
    {report.data ? children : null}
  </>;
}

const metricCards = (items) => <section className="stitch-mgr-kpi-grid">{items.map(([label, value, detail]) => <SummaryCard key={label} label={label} value={value} detail={detail} />)}</section>;

export function ManagerDriverAnalyticsPage() {
  const report = useReport('/manager/reports/driver-performance');
  const d = report.data;
  return <ReportFrame code="MGR-004" title="Analisis Driver" description="Aktivitas dan status verifikasi driver untuk periode yang dipilih." report={report} notice={<GatedFeatureNotice gateId="TD-23" title="Metrik agregat" description="Laporan menampilkan status verifikasi dan perjalanan yang tersedia." />}>
    {metricCards([['Driver disetujui', integer.format(d.approvedDrivers ?? 0), 'Status verifikasi saat ini'], ['Driver online', integer.format(d.onlineDrivers ?? 0), 'Dari driver yang disetujui'], ['Driver aktif periode ini', integer.format(d.activeDriversInPeriod ?? 0), `${d.completedTrips ?? 0} perjalanan selesai`], ['Rata-rata perjalanan', d.averageCompletedTripsPerActiveDriver == null ? '—' : d.averageCompletedTripsPerActiveDriver, 'Per driver aktif dalam periode']])}
    <section className="card"><h2>Status verifikasi</h2><DataTable caption="Distribusi status verifikasi driver" columns={[{ key: 'status', label: 'Status' }, { key: 'total', label: 'Jumlah Driver', numeric: true }]} rows={d.verificationDistribution ?? []} emptyMessage="Belum ada data driver." /></section>
  </ReportFrame>;
}

export function ManagerCustomerAnalyticsPage() {
  return <ManagerCustomerRetentionAnalyticsPage />;
}

export function ManagerCustomerRetentionAnalyticsPage() {
  const report = useReport('/manager/reports/customer-performance');
  const data = report.data;
  const segments = Array.isArray(data?.frequencySegments)
    ? data.frequencySegments
    : [];
  const percentLabel = (value) => value == null ? 'Belum ada pembanding' : `${Number(value).toFixed(1)}%`;
  const retentionDetail = data?.retentionRate == null
    ? 'Belum ada Pelanggan aktif pada periode sebelumnya'
    : `${integer.format(data.retainedCustomers ?? 0)} dari ${integer.format(data.previousPeriodCustomers ?? 0)} Pelanggan periode sebelumnya kembali memesan`;
  return <ReportFrame
    code="MGR-005"
    title="Analisis Pelanggan"
    description="Segmentasi berdasarkan aktivitas pesanan dan retensi antarrentang waktu."
    report={report}
    notice={<ReadOnlyNotice
      title="Agregat tanpa identitas Pelanggan"
      description="Pesanan pertama berarti pesanan paling awal yang tercatat pada runtime. Pelanggan kembali pernah memesan pada rentang sebelumnya yang sama panjang; repeat berarti memiliki dua atau lebih pesanan dalam periode terpilih."
    />}
  >
    {metricCards([
      ['Akun fixture aktif', integer.format(data?.activeCustomers ?? 0), 'Akun lokal yang dapat masuk'],
      ['Pelanggan aktif periode ini', integer.format(data?.orderingCustomers ?? 0), `${integer.format(data?.orders ?? 0)} pesanan tercatat`],
      ['Pesanan pertama tercatat', integer.format(data?.newCustomers ?? 0), 'Pelanggan tanpa pesanan lebih awal di runtime'],
      ['Pelanggan kembali', integer.format(data?.returningCustomers ?? 0), 'Juga memesan pada periode sebelumnya'],
      ['Repeat dalam periode', integer.format(data?.repeatCustomers ?? 0), `${percentLabel(data?.repeatCustomerRate)} dari pelanggan aktif`],
      ['Retensi periode', percentLabel(data?.retentionRate), retentionDetail],
      ['Rata-rata pesanan', Number(data?.averageOrdersPerActiveCustomer ?? 0).toFixed(2), 'Per Pelanggan aktif pada periode ini'],
    ])}
    <section className="card">
      <h2>Frekuensi pesanan per Pelanggan</h2>
      <DataTable
        caption="Jumlah Pelanggan menurut frekuensi pesanan pada periode terpilih"
        columns={[
          { key: 'segment', label: 'Frekuensi' },
          { key: 'customerCount', label: 'Jumlah Pelanggan', numeric: true, render: (row) => integer.format(row.customerCount ?? 0) },
        ]}
        rows={segments}
        emptyMessage="Belum ada aktivitas Pelanggan pada rentang ini."
      />
    </section>
  </ReportFrame>;
}

export function ManagerRevenueReportPage() {
  const report = useReport('/manager/reports/revenue'); const rows = Array.isArray(report.data) ? report.data : [];
  const totals = rows.reduce((a, r) => ({ completed: a.completed + (r.completed || 0), gross: a.gross + (r.grossCash || 0), paid: a.paid + (r.paidTotal || 0), commission: a.commission + (r.companyCommission || 0), driver: a.driver + (r.driverNetIncome || 0), pending: a.pending + (r.pendingCash || 0) }), { completed: 0, gross: 0, paid: 0, commission: 0, driver: 0, pending: 0 });
  const exportReport = () => {
    const csv = createCsvBlob({
      columns: [
        { key: 'period', label: 'Periode', type: 'text' },
        { key: 'completed', label: 'Selesai', type: 'number' },
        { key: 'cancelled', label: 'Dibatalkan', type: 'number' },
        { key: 'noDriver', label: 'Tanpa Driver', type: 'number' },
        { key: 'grossCash', label: 'Bruto Tunai (Rp)', type: 'number' },
        { key: 'paidTotal', label: 'Pembayaran Lunas (Rp)', type: 'number' },
        { key: 'companyCommission', label: 'Komisi Perusahaan (Rp)', type: 'number' },
        { key: 'driverNetIncome', label: 'Pendapatan Driver (Rp)', type: 'number' },
      ],
      rows: rows.map((row) => ({
        period: periodLabel(row.period),
        completed: Number(row.completed),
        cancelled: Number(row.cancelled),
        noDriver: Number(row.noDriver),
        grossCash: Number(row.grossCash),
        paidTotal: Number(row.paidTotal),
        companyCommission: Number(row.companyCommission),
        driverNetIncome: Number(row.driverNetIncome),
      })),
    });
    const url = URL.createObjectURL(csv);
    const anchor = document.createElement('a');
    anchor.href = url;
    anchor.download = createSafeCsvFilename(`laporan-pendapatan-${report.from?.slice(0, 10) ?? 'periode'}-${report.to?.slice(0, 10) ?? ''}`);
    anchor.click();
    window.setTimeout(() => URL.revokeObjectURL(url), 0);
  };
  return <ReportFrame code="MGR-006" title="Laporan Pendapatan" description="Laporan memisahkan pembayaran tercatat dari komisi yang sudah diselesaikan." report={report} notice={<ReadOnlyNotice title="Komisi dihitung dari ledger settlement" description="Komisi 15% dan bagian Driver 85% hanya dihitung untuk pesanan selesai yang pembayarannya lunas. Promo tidak mengurangi dasar komisi." />}>
    {metricCards([['Perjalanan selesai', integer.format(totals.completed), 'Pada rentang yang dipilih'], ['Pembayaran lunas', money.format(totals.paid), 'Semua metode dengan status PAID'], ['Komisi perusahaan', money.format(totals.commission), '15% dari ongkir eligible'], ['Pendapatan Driver', money.format(totals.driver), '85% dari ongkir eligible']])}
    <section className="card"><div className="section-header"><h2>Rincian pendapatan per periode</h2><button className="btn btn-secondary" type="button" onClick={exportReport} disabled={report.loading || Boolean(report.error) || rows.length === 0}>Unduh CSV</button></div><DataTable caption="Laporan pendapatan dan komisi per periode" columns={[{ key: 'period', label: 'Periode', render: (r) => periodLabel(r.period) }, { key: 'completed', label: 'Selesai', numeric: true }, { key: 'cancelled', label: 'Dibatalkan', numeric: true }, { key: 'noDriver', label: 'Tanpa Driver', numeric: true }, { key: 'grossCash', label: 'Bruto Tunai', numeric: true, render: (r) => money.format(r.grossCash || 0) }, { key: 'paidTotal', label: 'Pembayaran Lunas', numeric: true, render: (r) => money.format(r.paidTotal || 0) }, { key: 'companyCommission', label: 'Komisi', numeric: true, render: (r) => money.format(r.companyCommission || 0) }, { key: 'driverNetIncome', label: 'Pendapatan Driver', numeric: true, render: (r) => money.format(r.driverNetIncome || 0) }]} rows={rows} emptyMessage="Belum ada data pembayaran untuk periode ini." /></section>
  </ReportFrame>;
}

export function ManagerCompanyReportPage() {
  const report = useReport('/manager/reports/company'); const rows = Array.isArray(report.data) ? report.data : [];
  const exportReport = () => {
    const csv = createCsvBlob({
      columns: [
        { key: 'period', label: 'Periode', type: 'text' },
        { key: 'completed', label: 'Selesai', type: 'number' },
        { key: 'cancelled', label: 'Dibatalkan', type: 'number' },
        { key: 'noDriver', label: 'Tanpa Driver', type: 'number' },
        { key: 'grossCash', label: 'Bruto Tunai (Rp)', type: 'number' },
        { key: 'paidTotal', label: 'Pembayaran Lunas (Rp)', type: 'number' },
        { key: 'companyCommission', label: 'Komisi Perusahaan (Rp)', type: 'number' },
        { key: 'driverNetIncome', label: 'Pendapatan Driver (Rp)', type: 'number' },
      ],
      rows: rows.map((row) => ({
        period: periodLabel(row.period),
        completed: Number(row.completed),
        cancelled: Number(row.cancelled),
        noDriver: Number(row.noDriver),
        grossCash: Number(row.grossCash),
        paidTotal: Number(row.paidTotal),
        companyCommission: Number(row.companyCommission),
        driverNetIncome: Number(row.driverNetIncome),
      })),
    });
    const url = URL.createObjectURL(csv);
    const anchor = document.createElement('a');
    anchor.href = url;
    anchor.download = createSafeCsvFilename(`laporan-perusahaan-${report.from?.slice(0, 10) ?? 'periode'}`);
    anchor.click();
    window.setTimeout(() => URL.revokeObjectURL(url), 0);
  };
  return <ReportFrame code="MGR-007" title="Laporan Perusahaan" description="Ringkasan volume, pembayaran lunas, dan komisi pada pesanan yang memenuhi syarat." report={report} notice={<ReadOnlyNotice title="Komisi memakai ledger settlement" description="Komisi dan pendapatan Driver dihitung dari ongkir eligible pesanan yang selesai dan sudah lunas." />}>
    <section className="content-section"><div className="section-header"><h2>Ringkasan periode</h2><button className="btn btn-secondary" type="button" onClick={exportReport} disabled={report.loading || Boolean(report.error) || rows.length === 0}>Unduh CSV</button></div><DataTable caption="Laporan perusahaan per periode" columns={[{ key: 'period', label: 'Periode', render: (r) => periodLabel(r.period) }, { key: 'completed', label: 'Selesai', numeric: true }, { key: 'cancelled', label: 'Dibatalkan', numeric: true }, { key: 'noDriver', label: 'Tanpa Driver', numeric: true }, { key: 'grossCash', label: 'Bruto Tunai', numeric: true, render: (r) => money.format(r.grossCash || 0) }, { key: 'paidTotal', label: 'Pembayaran Lunas', numeric: true, render: (r) => money.format(r.paidTotal || 0) }, { key: 'companyCommission', label: 'Komisi', numeric: true, render: (r) => money.format(r.companyCommission || 0) }, { key: 'driverNetIncome', label: 'Pendapatan Driver', numeric: true, render: (r) => money.format(r.driverNetIncome || 0) }]} rows={rows} emptyMessage="Belum ada data perusahaan pada periode ini." /></section>
  </ReportFrame>;
}

export function ManagerMerchantAnalyticsPage() {
  const report = useReport('/manager/reports/merchant-performance'); const d = report.data ?? {};
  const notice = report.meta?.simulationMode
    ? <ReadOnlyNotice title="Pesanan Merchant lokal" description="Ringkasan mengikuti pesanan Makanan yang tercatat di backend lokal dan tidak menghubungi Merchant sungguhan." />
    : report.meta?.foodOrderingEnabled
      ? <ReadOnlyNotice title="Performa Merchant" description="Ringkasan dihitung dari pesanan Makanan yang tercatat pada periode terpilih." />
      : <GatedFeatureNotice gateId="CR-001" title="Pesanan makanan belum diaktifkan" description="Katalog merchant dapat ditinjau, tetapi alur pesanan makanan masih belum aktif. Angka periode ini hanya menghitung pesanan yang tercatat." />;
  return <ReportFrame code="MGR-010" title="Performa Merchant & Operasional Makanan" description="Agregat katalog dan pesanan makanan yang tersedia di backend." report={report} notice={notice}>
    {metricCards([['Merchant aktif', integer.format(d.activeMerchants ?? 0), 'Diizinkan menerima pesanan baru'], ['Pesanan makanan', integer.format(d.foodOrders ?? 0), 'Dalam rentang yang dipilih'], ['Tingkat penyelesaian', d.completionRate == null ? '—' : `${d.completionRate}%`, 'Dari pesanan makanan tercatat']])}
    <section className="card"><DataTable caption="Performa merchant makanan" columns={[{ key: 'merchantName', label: 'Merchant' }, { key: 'totalOrders', label: 'Pesanan', numeric: true }, { key: 'completedOrders', label: 'Selesai', numeric: true }, { key: 'openOrders', label: 'Berjalan', numeric: true }]} rows={d.merchants ?? []} emptyMessage="Belum ada merchant atau pesanan makanan pada periode ini." /></section>
  </ReportFrame>;
}

export function ManagerPromoAnalyticsPage() {
  const report = useReport('/manager/reports/promo-performance');
  const data = report.data ?? {};
  const notice = report.meta?.simulationMode
    ? <ReadOnlyNotice title="Penggunaan Promo lokal" description="Promo terpakai dihitung setelah pesanan selesai dan pembayarannya lunas. Pesanan aktif ditampilkan sebagai menunggu." />
    : <ReadOnlyNotice title="Angka mengikuti status redemption" description="Promo berstatus CAPTURED dihitung sebagai pemakaian. Reservasi dan pembalikan refund ditampilkan terpisah." />;
  return <ReportFrame code="MGR-012" title="Analisis Penggunaan Promo" description="Pemakaian dan nilai diskon dari Promo yang tercatat pada pesanan." report={report} notice={notice}>
    {metricCards([
      ['Promo terpakai', integer.format(data.capturedRedemptions ?? 0), 'Redemption berstatus CAPTURED'],
      ['Pesanan dengan Promo', integer.format(data.ordersWithPromo ?? 0), 'Pesanan unik berstatus CAPTURED'],
      ['Total diskon', money.format(data.capturedDiscount ?? 0), 'Dijumlahkan dari nilai redemption'],
      ['Menunggu penyelesaian', integer.format(data.reservedRedemptions ?? 0), `${money.format(data.reservedDiscount ?? 0)} nilai diskon tertahan`],
    ])}
    <section className="card"><h2>Tren harian</h2><DataTable caption="Pemakaian Promo per hari" columns={[
      { key: 'period', label: 'Tanggal', render: (row) => periodLabel(row.period) },
      { key: 'redemptions', label: 'Promo terpakai', numeric: true },
      { key: 'orders', label: 'Pesanan', numeric: true },
      { key: 'discount', label: 'Nilai diskon', numeric: true, render: (row) => money.format(row.discount ?? 0) },
    ]} rows={data.byDay ?? []} emptyMessage="Belum ada Promo yang tercatat pada rentang ini." /></section>
    <section className="card"><h2>Rincian kode Promo</h2><DataTable caption="Performa per kode Promo" columns={[
      { key: 'code', label: 'Kode' },
      { key: 'title', label: 'Nama Promo' },
      { key: 'redemptions', label: 'Terpakai', numeric: true },
      { key: 'orders', label: 'Pesanan', numeric: true },
      { key: 'discount', label: 'Nilai diskon', numeric: true, render: (row) => money.format(row.discount ?? 0) },
      { key: 'pending', label: 'Menunggu', numeric: true },
    ]} rows={data.byPromo ?? []} emptyMessage="Belum ada kode Promo yang digunakan." /></section>
  </ReportFrame>;
}

export function ManagerAreaPriorityPage({ mode = 'saw' }) {
  const isRawMode = mode === 'raw';
  const [showSawResult, setShowSawResult] = useState(false);
  const report = useReport('/manager/reports/area-priority');
  const rawRows = Array.isArray(report.data) ? report.data : [];
  const showRanked = !isRawMode && showSawResult;
  const rows = showRanked
    ? rawRows
    : [...rawRows].sort((a, b) => (b.orders ?? 0) - (a.orders ?? 0));
  const criteria = report.meta?.criteria ?? [];
  const columns = [
    ...(showRanked ? [{ key: 'rank', label: 'Peringkat', numeric: true, render: (row) => renderRankCell(row.rank) }] : []),
    { key: 'name', label: 'Kecamatan (Kab. Kebumen)' },
    { key: 'orders', label: 'Pesanan', numeric: true, render: (row) => integer.format(row.orders) },
    { key: 'completionRate', label: 'Selesai', numeric: true, render: (row) => `${row.completionRate}%` },
    { key: 'cancellationRate', label: 'Batal / tanpa Driver', numeric: true, render: (row) => `${row.cancellationRate}%` },
    { key: 'averageWaitMinutes', label: 'Tunggu Driver', numeric: true, render: (row) => row.averageWaitMinutes == null ? 'Belum ada sampel' : `${row.averageWaitMinutes} menit` },
    { key: 'activeDrivers', label: 'Driver melayani', numeric: true, render: (row) => integer.format(row.activeDrivers) },
    ...(showRanked ? [
      { key: 'preference', label: 'Nilai preferensi (V)', numeric: true, render: (row) => row.score == null ? '—' : Number(row.score).toFixed(4) },
      { key: 'score', label: 'Skor (%)', numeric: true, render: (row) => row.score == null ? '—' : `${(row.score * 100).toFixed(1)}%` },
    ] : []),
  ];
  const normalizationColumns = [
    { key: 'name', label: 'Kecamatan (Kab. Kebumen)' },
    ...criteria.map((criterion) => ({
      key: criterion.key,
      label: criterion.label,
      numeric: true,
      render: (row) => row.normalizedValues?.[criterion.key] == null ? '—' : Number(row.normalizedValues[criterion.key]).toFixed(4),
    })),
  ];
  return <ReportFrame
    code={isRawMode ? 'MGR-015' : 'MGR-014'}
    title={isRawMode ? 'Data Zona Pra-SAW' : 'SPK Prioritas Wilayah Layanan'}
    description={
      isRawMode
        ? 'Data mentah pesanan dan kinerja per kecamatan di Kabupaten Kebumen sebelum dilakukan perhitungan metode SAW.'
        : 'Peringkat zona berdasarkan aktivitas pesanan dan kinerja layanan dengan metode SAW.'
    }
    report={report}
    notice={<ReadOnlyNotice
      title={isRawMode ? 'Data mentah wilayah (belum di-SAW)' : 'Rekomendasi untuk evaluasi Manajer'}
      description="Data dihitung dari pesanan pada periode terpilih per kecamatan di Kabupaten Kebumen; jumlah Driver adalah Driver unik yang melayani pesanan di zona tersebut."
    />}
  >
    {!isRawMode ? (
      <section className="card">
        <h2>Kriteria dan bobot SAW</h2>
        <DataTable caption="Kriteria penilaian prioritas wilayah dengan metode SAW" columns={[
          { key: 'label', label: 'Kriteria' },
          { key: 'weight', label: 'Bobot', numeric: true, render: (row) => `${Math.round(row.weight * 100)}%` },
          { key: 'type', label: 'Jenis', render: (row) => row.type === 'benefit' ? 'Benefit' : 'Cost' },
        ]} rows={criteria} emptyMessage="Kriteria belum tersedia." />
        {!showSawResult ? (
          <div className="page-actions" style={{ marginTop: '1rem' }}>
            <button type="button" className="btn btn-primary" onClick={() => setShowSawResult(true)}>
              Hitung Peringkat SAW
            </button>
          </div>
        ) : null}
      </section>
    ) : null}
    {showRanked ? (
      <section className="card">
        <h2>Matriks Normalisasi (R)</h2>
        <p className="page-subtitle">Benefit: nilai / nilai maksimum. Cost: nilai minimum / nilai.</p>
        <DataTable caption="Matriks normalisasi zona layanan" columns={normalizationColumns} rows={rows} emptyMessage="Belum ada data normalisasi." />
      </section>
    ) : null}
    <section className="card">
      <h2>{showRanked ? 'Nilai Preferensi (V) & Peringkat zona' : 'Data zona (belum di-SAW)'}</h2>
      <DataTable
        caption={isRawMode ? 'Data mentah zona layanan per kecamatan' : 'Peringkat zona layanan berdasarkan skor SAW'}
        columns={columns}
        rows={rows}
        emptyMessage="Belum ada pesanan bertitik jemput pada periode ini."
      />
    </section>
  </ReportFrame>;
}

export function ManagerAreaPreSawPage() {
  return <ManagerAreaPriorityPage mode="raw" />;
}

export function ManagerDriverRatingAnalyticsPage() {
  const report = useReport('/manager/reports/driver-performance');
  const data = report.data;
  const ratingRows = Array.isArray(data?.ratingsByDriver)
    ? data.ratingsByDriver
    : [];
  const average = data?.averageRating == null
    ? 'Belum ada rating'
    : `${Number(data.averageRating).toFixed(1)} / 5`;
  return <ReportFrame
    code="MGR-004"
    title="Analisis Driver"
    description="Ringkasan aktivitas dan rating Driver dalam periode terpilih."
    report={report}
    notice={<ReadOnlyNotice
      title="Ringkasan rating agregat"
      description="Hanya rata-rata dan jumlah rating per Driver. Identitas Pelanggan, komentar, dan rincian pesanan tidak ditampilkan. Rating yang diubah dihitung pada tanggal perubahan terakhir."
    />}
  >
    {metricCards([
      ['Driver disetujui', integer.format(data?.approvedDrivers ?? 0), 'Status verifikasi saat ini'],
      ['Driver online', integer.format(data?.onlineDrivers ?? 0), 'Dari Driver yang disetujui'],
      ['Driver aktif periode ini', integer.format(data?.activeDriversInPeriod ?? 0), `${data?.completedTrips ?? 0} perjalanan selesai`],
      ['Rata-rata perjalanan', data?.averageCompletedTripsPerActiveDriver ?? '—', 'Per Driver aktif dalam periode'],
      ['Rata-rata rating', average, `${integer.format(data?.ratedOrdersInPeriod ?? 0)} rating diperbarui dalam periode`],
    ])}
    <section className="card">
      <h2>Status verifikasi</h2>
      <DataTable
        caption="Distribusi status verifikasi Driver"
        columns={[
          { key: 'status', label: 'Status' },
          { key: 'total', label: 'Jumlah Driver', numeric: true },
        ]}
        rows={data?.verificationDistribution ?? []}
        emptyMessage="Belum ada data Driver."
      />
    </section>
    <section className="card">
      <h2>Rating per Driver</h2>
      <DataTable
        caption="Rata-rata dan jumlah rating terkini per Driver"
        columns={[
          { key: 'driverName', label: 'Driver' },
          { key: 'averageRating', label: 'Rata-rata rating', numeric: true, render: (row) => `${Number(row.averageRating).toFixed(1)} / 5` },
          { key: 'ratingCount', label: 'Jumlah rating', numeric: true, render: (row) => integer.format(row.ratingCount ?? 0) },
        ]}
        rows={ratingRows}
        emptyMessage="Belum ada rating untuk rentang tanggal ini."
      />
    </section>
  </ReportFrame>;
}

export function ManagerNotificationsPage() {
  const [items, setItems] = useState([]); const [loading, setLoading] = useState(true); const [error, setError] = useState('');
  const load = useCallback(async () => { setLoading(true); setError(''); try { const response = await api.get('/manager/notifications?limit=50'); setItems(Array.isArray(response?.data) ? response.data : []); } catch (err) { setError(err?.message || 'Gagal memuat notifikasi.'); } finally { setLoading(false); } }, []);
  useEffect(() => { const timer = window.setTimeout(() => load(), 0); return () => window.clearTimeout(timer); }, [load]);
  return <><Breadcrumbs items={[{ label: 'Notifikasi Manajer' }]} /><PageHeader eyebrow="MGR-008 · Sistem" title="Notifikasi Manajer" description="Pemberitahuan yang dialamatkan ke akun Manajer saat ini." actions={<button className="btn btn-secondary btn-pill" onClick={load} disabled={loading}>{loading ? 'Memuat…' : 'Muat Ulang'}</button>} /><ReadOnlyNotice title="Notifikasi baca-saja" description="Status notifikasi tidak dapat diubah dari portal ini." />{error ? <section className="state-card state-error" role="alert"><p>{error}</p></section> : null}{loading ? <section className="state-card" role="status"><h2>Memuat notifikasi</h2></section> : <section className="card"><DataTable caption="Daftar notifikasi Manajer" columns={[{ key: 'title', label: 'Notifikasi' }, { key: 'body', label: 'Detail' }, { key: 'createdAt', label: 'Waktu', render: (r) => periodLabel(r.createdAt) }, { key: 'readAt', label: 'Status', render: (r) => <StatusBadge label={r.readAt ? 'Dibaca' : 'Baru'} tone={r.readAt ? 'neutral' : 'info'} /> }]} rows={items} emptyMessage="Belum ada notifikasi untuk akun Manajer ini." /></section>}</>;
}
