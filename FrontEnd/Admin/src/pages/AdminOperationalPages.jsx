import { useCallback, useEffect, useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import { api, getPrivateFile, getStoredSession } from '../api/client';
import { DataTable } from '../components/DataTable';
import { StatusBadge } from '../components/StatusBadge';
import { downloadCsv } from '../utils/csv';

function PageHeader({ screen, title, description, actions }) {
  return <header className="page-header"><div><div className="screen-label"><StatusBadge label="Data backend" tone="info" prefix="[API]" /><span>{screen?.matrixAlias} · {screen?.stitchId} · {screen?.row}/17</span></div><h1 className="page-title" tabIndex={-1}>{title}</h1><p className="page-subtitle">{description}</p></div>{actions ? <div className="page-actions">{actions}</div> : null}</header>;
}

function useResource(path) {
  const [result, setResult] = useState({ key: '', data: null, error: '', loading: true });
  const [revision, setRevision] = useState(0);
  const reload = useCallback(() => setRevision((n) => n + 1), []);
  const key = `${path}:${revision}`;
  useEffect(() => {
    let alive = true;
    api.get(path).then((data) => { if (alive) setResult({ key, data, error: '', loading: false }); })
      .catch((err) => { if (alive) setResult({ key, data: null, error: err?.message || 'Gagal memuat data dari backend.', loading: false }); });
    return () => { alive = false; };
  }, [key, path]);
  const current = result.key === key ? result : { data: null, error: '', loading: true };
  return { ...current, reload };
}

function ResourceState({ loading, error, reload }) {
  if (loading) return <section className="state-card" role="status"><StatusBadge label="Memuat" tone="info" /><h2>Mengambil data operasional</h2><p>Data dimuat dari database backend.</p></section>;
  if (error) return <section className="state-card state-error" role="alert"><StatusBadge label="Gagal memuat" tone="error" /><h2>Data tidak dapat dimuat</h2><p>{error}</p><button type="button" className="btn btn-primary" onClick={reload}>Coba lagi</button></section>;
  return null;
}

function queryString(values) {
  const params = new URLSearchParams();
  Object.entries(values).forEach(([key, value]) => { if (value !== '' && value != null) params.set(key, value); });
  return params.toString();
}

function DateRange({ from, to, setFrom, setTo, onApply, loading }) {
  return <form className="card monitoring-select-filters" onSubmit={(event) => { event.preventDefault(); onApply(); }}>
    <label className="field-group"><span className="field-label">Dari tanggal</span><input className="field-input" type="date" value={from} onChange={(event) => setFrom(event.target.value)} required /></label>
    <label className="field-group"><span className="field-label">Sampai tanggal</span><input className="field-input" type="date" value={to} onChange={(event) => setTo(event.target.value)} required /></label>
    <button className="btn btn-primary" type="submit" disabled={loading}>Terapkan</button>
  </form>;
}

function fromToParams(from, to) {
  const start = new Date(`${from}T00:00:00.000Z`);
  const end = new Date(`${to}T00:00:00.000Z`);
  end.setUTCDate(end.getUTCDate() + 1);
  return queryString({ from: start.toISOString(), to: end.toISOString() });
}

const userStatusLabels = { ACTIVE: 'Aktif', PENDING_OTP: 'Menunggu OTP', SUSPENDED: 'Ditangguhkan', BLOCKED: 'Diblokir' };
const orderStatusLabels = { CREATED: 'Dibuat', SEARCHING: 'Mencari Driver', ACCEPTED: 'Diterima', MERCHANT_ACCEPTED: 'Diterima Admin', PREPARING: 'Disiapkan Admin', READY_FOR_PICKUP: 'Siap dijemput', DRIVER_ASSIGNED: 'Driver ditugaskan', DRIVER_EN_ROUTE: 'Menuju jemput', DRIVER_ARRIVED: 'Driver tiba', PICKED_UP: 'Sudah dijemput', IN_TRANSIT: 'Sedang diantar', DELIVERED: 'Terkirim', IN_TRIP: 'Dalam perjalanan', COMPLETED: 'Selesai', CANCELLED: 'Dibatalkan', NO_DRIVER: 'Tanpa Driver', FAILED: 'Gagal' };
const foodAdminActions = {
  CREATED: { status: 'MERCHANT_ACCEPTED', label: 'Terima pesanan' },
  MERCHANT_ACCEPTED: { status: 'PREPARING', label: 'Mulai persiapan' },
  PREPARING: { status: 'READY_FOR_PICKUP', label: 'Tandai siap diambil' },
};
const stamp = (value) => value ? new Intl.DateTimeFormat('id-ID', { dateStyle: 'medium', timeStyle: 'short' }).format(new Date(value)) : '—';
const money = (value) => value == null ? '—' : new Intl.NumberFormat('id-ID', { style: 'currency', currency: 'IDR', maximumFractionDigits: 0 }).format(Number(value));

export function AdminCustomersPage({ screen }) {
  const [search, setSearch] = useState('');
  const [status, setStatus] = useState('');
  const [submittedSearch, setSubmittedSearch] = useState('');
  const path = `/admin/users?${queryString({ role: 'customer', limit: '50', status, search: submittedSearch })}`;
  const { data, loading, error, reload } = useResource(path);
  const columns = [
    { key: 'name', label: 'Nama', render: (row) => <Link to={`/customers/${row.id}`}>{row.name}</Link> },
    { key: 'phone', label: 'Nomor HP' }, { key: 'email', label: 'Email' },
    { key: 'accountStatus', label: 'Status', render: (row) => <StatusBadge label={userStatusLabels[row.accountStatus] || row.accountStatus} tone={row.accountStatus === 'ACTIVE' ? 'success' : 'neutral'} /> },
    { key: 'createdAt', label: 'Terdaftar', render: (row) => stamp(row.createdAt) },
  ];
  return <><PageHeader screen={screen} title="Daftar Pelanggan" description="Cari akun pelanggan dan tinjau statusnya dari database." actions={<button className="btn btn-secondary btn-pill" onClick={reload} disabled={loading}>Muat ulang</button>} />
    <form className="card monitoring-select-filters" onSubmit={(event) => { event.preventDefault(); setSubmittedSearch(search); }}>
      <label className="field-group"><span className="field-label">Cari pelanggan</span><input className="field-input" value={search} onChange={(event) => setSearch(event.target.value)} placeholder="Nama, email, telepon, atau ID" /></label>
      <label className="field-group"><span className="field-label">Status akun</span><select className="field-select" value={status} onChange={(event) => setStatus(event.target.value)}><option value="">Semua status</option>{Object.entries(userStatusLabels).map(([key, label]) => <option key={key} value={key}>{label}</option>)}</select></label>
      <button className="btn btn-primary" type="submit">Cari</button>
    </form><ResourceState loading={loading} error={error} reload={reload} />
    {!loading && !error ? <section className="card"><DataTable caption="Pelanggan" columns={columns} rows={data?.data ?? []} emptyMessage="Belum ada pelanggan yang cocok dengan filter." /><p className="page-subtitle">{data?.meta?.total ?? 0} pelanggan ditemukan</p></section> : null}</>;
}

export function AdminCustomerDetailPage({ screen }) {
  const { userId } = useParams();
  const { data, loading, error, reload } = useResource(`/admin/users/${encodeURIComponent(userId)}`);
  const [status, setStatus] = useState('');
  const [reason, setReason] = useState('');
  const [busy, setBusy] = useState(false);
  const [actionError, setActionError] = useState('');
  const user = data?.data;
  async function saveStatus(event) {
    event.preventDefault(); setBusy(true); setActionError('');
    try { await api.patch(`/admin/users/${encodeURIComponent(userId)}`, { accountStatus: status || user.accountStatus, reason }); setStatus(''); setReason(''); reload(); }
    catch (err) { setActionError(err?.message || 'Perubahan status gagal disimpan.'); }
    finally { setBusy(false); }
  }
  return <><PageHeader screen={screen} title="Detail Pelanggan" description="Periksa informasi akun dan riwayat pesanan terbaru." actions={<Link className="btn btn-secondary btn-pill" to="/customers">Kembali ke daftar</Link>} /><ResourceState loading={loading} error={error} reload={reload} />
    {user && !loading ? <><section className="stitch-dashboard-grid"><article className="stitch-panel-card"><h2>{user.name}</h2><p className="page-subtitle">{user.publicId || user.id} · customer</p><dl className="detail-list"><dt>Telepon</dt><dd>{user.phone || '—'}</dd><dt>Email</dt><dd>{user.email || '—'}</dd><dt>Status</dt><dd><StatusBadge label={userStatusLabels[user.accountStatus] || user.accountStatus} tone="info" /></dd><dt>Terdaftar</dt><dd>{stamp(user.createdAt)}</dd><dt>Terakhir diperbarui</dt><dd>{stamp(user.updatedAt)}</dd></dl></article>
      <form className="stitch-panel-card" onSubmit={saveStatus}><h2>Ubah status akun</h2><label className="field-group"><span className="field-label">Status</span><select className="field-select" value={status} onChange={(event) => setStatus(event.target.value)}><option value="ACTIVE">Aktif</option><option value="SUSPENDED">Ditangguhkan</option><option value="BLOCKED">Diblokir</option></select></label><label className="field-group"><span className="field-label">Alasan perubahan</span><textarea className="field-input" value={reason} onChange={(event) => setReason(event.target.value)} required minLength={3} /></label>{actionError ? <p role="alert" className="text-error">{actionError}</p> : null}<button className="btn btn-primary" disabled={busy || !reason.trim()}>{busy ? 'Menyimpan…' : 'Simpan status'}</button></form></section>
      <section className="card"><h2>Pesanan terbaru</h2><DataTable caption="Riwayat pesanan pelanggan" columns={[{ key: 'publicId', label: 'Kode' }, { key: 'serviceCode', label: 'Layanan' }, { key: 'status', label: 'Status', render: (row) => orderStatusLabels[row.status] || row.status }, { key: 'createdAt', label: 'Waktu', render: (row) => stamp(row.createdAt) }]} rows={user.recentOrders ?? []} emptyMessage="Belum ada pesanan." /></section></> : null}</>;
}

export function AdminDriversPage({ screen }) {
  const [search, setSearch] = useState(''); const [submitted, setSubmitted] = useState(''); const [status, setStatus] = useState('');
  const path = `/admin/driver-verifications?${queryString({ limit: '50', search: submitted, status: status || 'PENDING' })}`;
  const { data, loading, error, reload } = useResource(path);
  const columns = [
    { key: 'name', label: 'Driver', render: (row) => <Link to={`/drivers/${row.id}`}>{row.name}</Link> },
    { key: 'phone', label: 'Nomor HP' }, { key: 'verificationStatus', label: 'Verifikasi', render: (row) => <StatusBadge label={row.verificationStatus} tone={row.verificationStatus === 'APPROVED' ? 'success' : 'warning'} /> },
    { key: 'uploadedDocumentCount', label: 'Berkas terunggah', render: (row) => `${row.uploadedDocumentCount}/${row.documentCount}` },
  ];
  return <><PageHeader screen={screen} title="Verifikasi & Daftar Driver" description="Pantau profil, kelengkapan dokumen, dan status operasional Driver." actions={<button className="btn btn-secondary btn-pill" onClick={reload} disabled={loading}>Muat ulang</button>} />
    <form className="card monitoring-select-filters" onSubmit={(event) => { event.preventDefault(); setSubmitted(search); }}><label className="field-group"><span className="field-label">Cari Driver</span><input className="field-input" value={search} onChange={(event) => setSearch(event.target.value)} placeholder="Nama, nomor, atau ID" /></label><label className="field-group"><span className="field-label">Status verifikasi</span><select className="field-select" value={status} onChange={(event) => setStatus(event.target.value)}><option value="">Menunggu</option><option value="APPROVED">Disetujui</option><option value="REJECTED">Ditolak</option></select></label><button className="btn btn-primary">Cari</button></form>
    <ResourceState loading={loading} error={error} reload={reload} />{!loading && !error ? <section className="card"><DataTable caption="Daftar driver" columns={columns} rows={data?.data ?? []} emptyMessage="Tidak ada Driver pada filter ini." /><p className="page-subtitle">{data?.meta?.total ?? 0} Driver</p></section> : null}</>;
}

export function AdminDriverDetailPage({ screen }) {
  const { driverId } = useParams(); const path = `/admin/driver-verifications/${encodeURIComponent(driverId)}`;
  const { data, loading, error, reload } = useResource(path); const driver = data?.data;
  const [reason, setReason] = useState(''); const [busy, setBusy] = useState(false); const [actionError, setActionError] = useState(''); const [openingDocument, setOpeningDocument] = useState('');
  async function openDocument(document) {
    const viewer = window.open('', '_blank');
    if (viewer) viewer.opener = null;
    setOpeningDocument(document.id);
    try {
      const blob = await getPrivateFile(`${path}/documents/${encodeURIComponent(document.id)}/file`);
      const objectUrl = URL.createObjectURL(blob);
      if (viewer) viewer.location.href = objectUrl;
      else window.open(objectUrl, '_blank', 'noopener,noreferrer');
      window.setTimeout(() => URL.revokeObjectURL(objectUrl), 60_000);
    } catch (err) {
      viewer?.close();
      setActionError(err?.message || 'Berkas privat tidak dapat dibuka.');
    } finally { setOpeningDocument(''); }
  }
  async function decide(decision) {
    if (decision === 'REJECTED' && !reason.trim()) { setActionError('Tuliskan alasan penolakan terlebih dahulu.'); return; }
    setBusy(true); setActionError('');
    try { await api.post(`/admin/driver-verifications/${encodeURIComponent(driverId)}/decision`, { decision, ...(reason.trim() ? { reason: reason.trim() } : {}) }); reload(); }
    catch (err) { setActionError(err?.message || 'Keputusan tidak dapat disimpan.'); }
    finally { setBusy(false); }
  }
  const uploadedTypes = new Set((driver?.documents ?? []).filter((document) => document.hasPrivateFile).map((document) => document.documentType));
  const canApprove = ['KTP', 'SIM', 'STNK'].every((type) => uploadedTypes.has(type));
  return <><PageHeader screen={screen} title="Verifikasi Dokumen & Kendaraan" description="Berkas identitas hanya dapat dibuka oleh Admin berwenang melalui sesi privat." actions={<Link className="btn btn-secondary btn-pill" to="/drivers">Kembali ke antrean</Link>} /><ResourceState loading={loading} error={error} reload={reload} />
    {driver && !loading ? <><section className="stitch-dashboard-grid"><article className="stitch-panel-card"><h2>{driver.name}</h2>{driver.simulationMode ? <StatusBadge label="Berkas contoh lokal" tone="warning" prefix="[Lokal]" /> : null}<p>{driver.publicId} · {driver.phone || 'Nomor tidak tersedia'}</p><p>Status verifikasi: <StatusBadge label={driver.verificationStatus} tone="info" /></p><h3>Dokumen</h3><DataTable caption="Status dokumen Driver" columns={[{ key: 'documentType', label: 'Jenis' }, { key: 'status', label: 'Status' }, { key: 'hasPrivateFile', label: 'Berkas', render: (row) => row.hasPrivateFile ? <button className="btn btn-secondary btn-small" disabled={openingDocument === row.id} onClick={() => openDocument(row)}>{openingDocument === row.id ? 'Membuka…' : 'Lihat berkas'}</button> : 'Belum tersedia' }, { key: 'reviewNote', label: 'Catatan', render: (row) => row.reviewNote || '—' }]} rows={driver.documents ?? []} emptyMessage="Belum ada data dokumen." /></article>
      <article className="stitch-panel-card"><h2>Kendaraan</h2><DataTable caption="Kendaraan terdaftar" columns={[{ key: 'vehicleType', label: 'Jenis' }, { key: 'brandModel', label: 'Model' }, { key: 'plateNumber', label: 'Plat nomor' }, { key: 'stnkNumber', label: 'Nomor STNK' }]} rows={driver.vehicles ?? []} emptyMessage="Belum ada kendaraan." /><p className="page-subtitle">Persetujuan hanya aktif saat tiga dokumen mempunyai berkas privat di server.</p></article></section>
      <section className="card"><label className="field-group"><span className="field-label">Catatan keputusan / alasan penolakan</span><textarea className="field-input" value={reason} onChange={(event) => setReason(event.target.value)} /></label>{actionError ? <p role="alert" className="text-error">{actionError}</p> : null}<div className="page-actions"><button className="btn btn-primary" disabled={busy || !canApprove} onClick={() => decide('APPROVED')}>Setujui Driver</button><button className="btn btn-secondary" disabled={busy || !reason.trim()} onClick={() => decide('REJECTED')}>Tolak & minta perbaikan</button></div></section></> : null}</>;
}

export function AdminOrderDetailPage({ screen }) {
  const { orderId } = useParams();
  const { data, loading, error, reload } = useResource(`/admin/orders/${encodeURIComponent(orderId)}`);
  const order = data?.data;
  const [tracking, setTracking] = useState(null);
  const [processingFoodOrder, setProcessingFoodOrder] = useState(false);
  const [foodActionError, setFoodActionError] = useState('');
  const canProcessFoodOrders = getStoredSession()?.permissions?.includes('admin.orders.manage') === true;

  async function advanceFoodOrder() {
    const action = foodAdminActions[order?.status];
    if (!action || !Number.isSafeInteger(Number(order?.version))) return;
    setProcessingFoodOrder(true);
    setFoodActionError('');
    try {
      await api.patch(`/admin/orders/${encodeURIComponent(orderId)}/food-status`, {
        version: Number(order.version),
      });
      reload();
    } catch (actionError) {
      setFoodActionError(actionError?.message || 'Status pesanan tidak dapat diperbarui.');
    } finally {
      setProcessingFoodOrder(false);
    }
  }

  useEffect(() => {
    let alive = true;
    const finalStatuses = ['COMPLETED', 'DELIVERED', 'CANCELLED', 'NO_DRIVER', 'FAILED'];
    async function loadTracking() {
      if (!order?.driverId || finalStatuses.includes(order.status)) {
        if (alive) setTracking(null);
        return;
      }
      try {
        const response = await api.get(`/orders/${encodeURIComponent(orderId)}/tracking`);
        if (alive) setTracking(response?.data ?? null);
      } catch {
        if (alive) setTracking(null);
      }
    }
    loadTracking();
    const timer = window.setInterval(loadTracking, 5000);
    return () => { alive = false; window.clearInterval(timer); };
  }, [order?.driverId, order?.status, orderId]);

  const pickup = order?.pickup;
  const dropoff = order?.dropoff;
  const liveLat = Number(tracking?.latitude);
  const liveLng = Number(tracking?.longitude);
  const hasLivePoint = Number.isFinite(liveLat) && Number.isFinite(liveLng);
  const mapPoints = [pickup, dropoff, hasLivePoint ? { lat: liveLat, lng: liveLng } : null]
    .filter((point) => point && Number.isFinite(Number(point.lat)) && Number.isFinite(Number(point.lng)));
  const bounds = mapPoints.length > 0
    ? `${Math.min(...mapPoints.map((point) => Number(point.lng))) - 0.015},${Math.min(...mapPoints.map((point) => Number(point.lat))) - 0.015},${Math.max(...mapPoints.map((point) => Number(point.lng))) + 0.015},${Math.max(...mapPoints.map((point) => Number(point.lat))) + 0.015}`
    : null;
  const etaSeconds = Number(tracking?.route?.durationSeconds);
  const liveEta = Number.isFinite(etaSeconds) && etaSeconds > 0 ? `${Math.max(1, Math.round(etaSeconds / 60))} menit${tracking.route.routeProvider === 'osrm' ? '' : ' · simulasi'}` : null;

  return <>
    <PageHeader screen={screen} title="Detail Pemesanan & Pelacakan" description="Rute, status, pembayaran, dan posisi Driver yang dibagikan untuk pesanan ini." actions={<Link className="btn btn-secondary btn-pill" to="/orders">Kembali ke daftar</Link>} />
    <ResourceState loading={loading} error={error} reload={reload} />
    {order && !loading ? <>
      <section className="stitch-dashboard-grid">
        <article className="stitch-panel-card">
          <h2>{order.publicId}</h2>
          <p>{order.serviceCode} · {orderStatusLabels[order.status] || order.status}</p>
          <dl className="detail-list">
            <dt>Pelanggan</dt><dd>{order.customerName || '—'}</dd>
            <dt>Driver</dt><dd>{order.driverName || 'Belum ditugaskan'}</dd>
            <dt>Tarif tercatat</dt><dd>{money(order.payment?.amount)}</dd>
            <dt>Pembayaran</dt><dd>{order.payment?.method || '—'} · {order.payment?.status || '—'}</dd>
            <dt>Dibuat</dt><dd>{stamp(order.createdAt)}</dd>
            <dt>Jemput</dt><dd>{pickup?.lat ?? '—'}, {pickup?.lng ?? '—'}</dd>
            <dt>Tujuan</dt><dd>{dropoff?.lat ?? '—'}, {dropoff?.lng ?? '—'}</dd>
            <dt>Posisi Driver</dt><dd>{hasLivePoint ? `${liveLat.toFixed(5)}, ${liveLng.toFixed(5)}` : 'Belum ada posisi GPS terbaru'}</dd>
            <dt>Lokasi diperbarui</dt><dd>{tracking?.recordedAt ? stamp(tracking.recordedAt) : '—'}</dd>
            <dt>ETA rute</dt><dd>{liveEta || 'Belum tersedia'}</dd>
          </dl>
        </article>
      </section>
      {order.serviceCode === 'FOOD' && canProcessFoodOrders && foodAdminActions[order.status] ? <section className="card">
        <h2>Proses pesanan Makanan</h2>
        <p className="page-subtitle">Admin menerima pesanan, memulai persiapan, lalu menandainya siap untuk Driver.</p>
        {foodActionError ? <p className="form-error" role="alert">{foodActionError}</p> : null}
        <button className="btn btn-primary" type="button" onClick={advanceFoodOrder} disabled={processingFoodOrder}>
          {processingFoodOrder ? 'Menyimpan...' : foodAdminActions[order.status].label}
        </button>
      </section> : null}
      {bounds ? <section className="card"><h2>Peta pesanan</h2><p className="page-subtitle">Posisi Driver diperbarui setiap lima detik saat pesanan aktif.</p><iframe title={`Peta pesanan ${order.publicId}`} width="100%" height="360" loading="lazy" src={`https://www.openstreetmap.org/export/embed.html?bbox=${encodeURIComponent(bounds)}&layer=mapnik${hasLivePoint ? `&marker=${liveLat},${liveLng}` : ''}`} /><p><a href={`https://www.openstreetmap.org/?mlat=${hasLivePoint ? liveLat : pickup.lat}&mlon=${hasLivePoint ? liveLng : pickup.lng}#map=14/${hasLivePoint ? liveLat : pickup.lat}/${hasLivePoint ? liveLng : pickup.lng}`} target="_blank" rel="noreferrer">Buka peta di OpenStreetMap</a></p></section> : null}
      <section className="card"><h2>Riwayat status</h2><DataTable caption="Riwayat status pesanan" columns={[{ key: 'fromStatus', label: 'Dari', render: (row) => row.fromStatus || '—' }, { key: 'toStatus', label: 'Ke' }, { key: 'actorRole', label: 'Aktor' }, { key: 'note', label: 'Catatan', render: (row) => row.note || '—' }, { key: 'createdAt', label: 'Waktu', render: (row) => stamp(row.createdAt) }]} rows={order.history ?? []} emptyMessage="Belum ada riwayat status." /></section>
    </> : null}
  </>;
}
export function AdminReportsPage({ screen }) {
  const today = new Date().toISOString().slice(0, 10); const [from, setFrom] = useState(today); const [to, setTo] = useState(today); const [range, setRange] = useState([today, today]);
  const path = `/admin/reports/orders?${fromToParams(range[0], range[1])}`; const { data, loading, error, reload } = useResource(path); const report = data?.data;
  const exportReport = () => {
    if (!report) return;
    const rows = [
      ['Ringkasan', 'Total pesanan', '', report.summary?.orders ?? 0, null],
      ['Ringkasan', 'Selesai', '', report.summary?.completed ?? 0, null],
      ['Ringkasan', 'Dibatalkan', '', report.summary?.cancelled ?? 0, null],
      ...(report.byService ?? []).map((row) => ['Layanan', row.serviceCode, '', row.total, null]),
      ...(report.byPayment ?? []).map((row) => ['Pembayaran', row.method, row.status, row.total, Number(row.amount)]),
      ...(report.byStatus ?? []).map((row) => ['Status pesanan', row.status, '', row.total, null]),
    ];
    downloadCsv(`laporan-operasional-${range[0]}-hingga-${range[1]}.csv`, ['Kelompok', 'Item', 'Status', 'Jumlah', 'Nilai (Rp)'], rows, [3, 4]);
  };
  return <><PageHeader screen={screen} title="Laporan Operasional Admin" description="Rekap pesanan, status, layanan, dan metode bayar untuk periode terpilih." actions={<><button className="btn btn-secondary btn-pill" type="button" onClick={exportReport} disabled={!report || loading || Boolean(error)}>Unduh CSV</button><button className="btn btn-secondary btn-pill" type="button" onClick={reload} disabled={loading}>Muat ulang</button></>} /><DateRange from={from} to={to} setFrom={setFrom} setTo={setTo} onApply={() => setRange([from, to])} loading={loading} /><ResourceState loading={loading} error={error} reload={reload} />{report && !loading ? <><section className="stitch-kpi-grid">{[['Total Pesanan', report.summary?.orders], ['Selesai', report.summary?.completed], ['Dibatalkan', report.summary?.cancelled]].map(([label, value]) => <article className="stitch-kpi-card" key={label}><span className="stitch-kpi-label">{label}</span><strong className="stitch-kpi-value tabular-nums">{value ?? 0}</strong></article>)}</section><section className="stitch-dashboard-grid"><article className="card"><h2>Pesanan per layanan</h2><DataTable caption="Rekap layanan" columns={[{ key: 'serviceCode', label: 'Layanan' }, { key: 'total', label: 'Pesanan' }]} rows={report.byService ?? []} emptyMessage="Tidak ada data pada periode ini." /></article><article className="card"><h2>Pembayaran</h2><DataTable caption="Rekap pembayaran" columns={[{ key: 'method', label: 'Metode' }, { key: 'status', label: 'Status' }, { key: 'total', label: 'Transaksi' }, { key: 'amount', label: 'Nilai', render: (row) => money(row.amount) }]} rows={report.byPayment ?? []} emptyMessage="Tidak ada transaksi pada periode ini." /></article></section></> : null}</>;
}

export function AdminCashPaymentsPage({ screen }) {
  const [status, setStatus] = useState(''); const path = `/admin/payments?${queryString({ limit: '50', status })}`; const { data, loading, error, reload } = useResource(path);
  const columns = [{ key: 'publicId', label: 'Pesanan' }, { key: 'customerName', label: 'Pelanggan' }, { key: 'driverName', label: 'Driver' }, { key: 'amount', label: 'Nominal', render: (row) => money(row.amount) }, { key: 'status', label: 'Status', render: (row) => <StatusBadge label={row.status} tone={row.status === 'PAID' ? 'success' : 'warning'} /> }, { key: 'createdAt', label: 'Dibuat', render: (row) => stamp(row.createdAt) }, { key: 'confirmedAt', label: 'Dikonfirmasi', render: (row) => stamp(row.confirmedAt) }];
  return <><PageHeader screen={screen} title="Pembayaran Tunai" description="Daftar transaksi CASH bersumber dari catatan pembayaran backend." actions={<button className="btn btn-secondary btn-pill" onClick={reload} disabled={loading}>Muat ulang</button>} /><label className="field-group"><span className="field-label">Status pembayaran</span><select className="field-select" value={status} onChange={(event) => setStatus(event.target.value)}><option value="">Semua</option><option value="PENDING">Menunggu</option><option value="UNPAID">Belum dibayar</option><option value="PAID">Dikonfirmasi</option><option value="CANCELLED">Dibatalkan</option></select></label><ResourceState loading={loading} error={error} reload={reload} />{!loading && !error ? <section className="card"><DataTable caption="Pembayaran tunai" columns={columns} rows={data?.data ?? []} emptyMessage="Tidak ada pembayaran tunai." /></section> : null}</>;
}

export function AdminServicesPricingPage({ screen }) {
  const { data, loading, error, reload } = useResource('/admin/services'); const rows = data?.data ?? [];
  return <><PageHeader screen={screen} title="Layanan & Tarif" description="Katalog dan parameter tarif yang aktif di konfigurasi backend. Halaman ini hanya baca; perubahan tarif tetap menunggu aturan TD-11." actions={<button className="btn btn-secondary btn-pill" onClick={reload} disabled={loading}>Muat ulang</button>} /><ResourceState loading={loading} error={error} reload={reload} />{!loading && !error ? <section className="card"><DataTable caption="Layanan dan tarif" columns={[{ key: 'code', label: 'Kode' }, { key: 'name', label: 'Nama' }, { key: 'isAvailableForNewOrders', label: 'Pemesanan baru', render: (row) => row.isAvailableForNewOrders ? 'Aktif' : 'Nonaktif' }, { key: 'tariff', label: 'Tarif minimum', render: (row) => money(row.tariff?.minimumFare) }, { key: 'perKmFare', label: 'Per km', render: (row) => money(row.tariff?.perKmFare) }, { key: 'unavailableReason', label: 'Catatan', render: (row) => row.tariffNote || row.unavailableReason || '—' }]} rows={rows} emptyMessage="Katalog layanan belum tersedia." /></section> : null}</>;
}

export function AdminComplaintsPage({ screen }) {
  const [queue, setQueue] = useState('complaints');
  const [status, setStatus] = useState('');
  const path = queue === 'complaints'
    ? `/admin/complaints?${queryString({ limit: '50', status })}`
    : `/admin/sos-events?${queryString({ limit: '50', status })}`;
  const { data, loading, error, reload } = useResource(path);
  const [busyId, setBusyId] = useState('');
  const [actionError, setActionError] = useState('');
  const [notes, setNotes] = useState({});
  const [auditId, setAuditId] = useState('');
  const [auditRows, setAuditRows] = useState([]);
  const currentUser = getStoredSession()?.user;
  const currentAdminId = currentUser?.publicId ?? currentUser?.id ?? '';
  const rows = data?.data ?? [];

  async function update(row, nextStatus) {
    const needsNote = queue === 'complaints'
      ? ['RESOLVED', 'CLOSED', 'REJECTED'].includes(nextStatus)
      : nextStatus === 'RESOLVED';
    const resolutionNote = notes[row.id]?.trim() || '';
    if (needsNote && !resolutionNote?.trim()) {
      setActionError('Isi catatan tindak lanjut sebelum menyelesaikan tiket.');
      return;
    }
    setBusyId(row.id);
    setActionError('');
    try {
      const endpoint = queue === 'complaints' ? 'complaints' : 'sos-events';
      await api.patch(`/admin/${endpoint}/${row.id}`, {
        status: nextStatus,
        ...(resolutionNote ? { resolutionNote } : {}),
      });
      reload();
    } catch (err) {
      setActionError(err?.message || 'Status tindak lanjut gagal diperbarui.');
    } finally {
      setBusyId('');
    }
  }

  async function assignToMe(row) {
    setBusyId(row.id);
    setActionError('');
    try {
      const endpoint = queue === 'complaints' ? 'complaints' : 'sos-events';
      await api.patch(`/admin/${endpoint}/${row.id}`, { assignedToMe: row.assignedAdmin?.id === currentAdminId ? false : true });
      reload();
    } catch (err) {
      setActionError(err?.message || 'Penanggung jawab gagal diperbarui.');
    } finally {
      setBusyId('');
    }
  }

  async function toggleAudit(row) {
    if (auditId === row.id) { setAuditId(''); return; }
    setAuditId(row.id);
    setAuditRows([]);
    try {
      const kind = queue === 'complaints' ? 'complaints' : 'sos-events';
      const response = await api.get(`/admin/${kind}/${row.id}/audit`);
      setAuditRows(response.data ?? []);
    } catch (err) {
      setActionError(err?.message || 'Riwayat tindak lanjut gagal dimuat.');
    }
  }

  const caseActions = (row, label, terminalStatuses) => <div className="field-group">
    <span className="field-label">Penanggung jawab: {row.assignedAdmin?.name || 'Belum ditugaskan'}</span>
    <button type="button" className="btn btn-secondary" disabled={busyId === row.id} onClick={() => assignToMe(row)}>
      {row.assignedAdmin?.id === currentAdminId ? 'Lepaskan dari saya' : 'Ambil tiket'}
    </button>
    <label className="field-group"><span className="sr-only">Catatan tindak lanjut {label}</span><textarea className="field-input" rows={2} maxLength={1000} value={notes[row.id] ?? ''} placeholder="Catatan tindak lanjut" onChange={(event) => setNotes((current) => ({ ...current, [row.id]: event.target.value }))} /></label>
    <label className="field-group"><span className="sr-only">Status {label}</span><select className="field-select" value={row.status} disabled={busyId === row.id || terminalStatuses.includes(row.status)} onChange={(event) => update(row, event.target.value)}>
      {label === 'keluhan' ? <><option value="OPEN" disabled={row.status !== 'OPEN'}>Terbuka</option><option value="IN_PROGRESS">Diproses</option><option value="RESOLVED">Selesai</option><option value="CLOSED">Ditutup</option><option value="REJECTED">Ditolak</option></> : <><option value="OPEN" disabled={row.status !== 'OPEN'}>Terbuka</option><option value="ACKNOWLEDGED">Ditangani</option><option value="RESOLVED">Selesai</option><option value="CANCELLED">Dibatalkan</option></>}
    </select></label>
    <button type="button" className="btn btn-secondary" onClick={() => toggleAudit(row)}>{auditId === row.id ? 'Tutup riwayat' : 'Riwayat'}</button>
    {auditId === row.id ? <ol className="support-audit-list">{auditRows.length ? auditRows.map((entry, index) => <li key={`${entry.action}-${entry.createdAt}-${index}`}><strong>{entry.action}</strong><br /><span>{entry.actorName || entry.actorRole || 'Sistem'} · {stamp(entry.createdAt)}</span>{entry.metadata?.resolutionNote ? <p>{entry.metadata.resolutionNote}</p> : null}</li>) : <li>Belum ada catatan audit.</li>}</ol> : null}
  </div>;

  const complaintColumns = [
    { key: 'subject', label: 'Keluhan', render: (row) => <><strong>{row.subject}</strong><br /><span>{row.body}</span>{row.resolutionNote ? <><br /><small>Catatan Admin: {row.resolutionNote}</small></> : null}</> },
    { key: 'complainantName', label: 'Pelapor' },
    { key: 'publicId', label: 'Pesanan', render: (row) => row.publicId || '—' },
    { key: 'status', label: 'Status', render: (row) => <StatusBadge label={row.status} tone={row.status === 'OPEN' ? 'warning' : 'info'} /> },
    { key: 'createdAt', label: 'Diterima', render: (row) => stamp(row.createdAt) },
    { key: 'actions', label: 'Tindak lanjut', render: (row) => caseActions(row, 'keluhan', ['RESOLVED', 'CLOSED', 'REJECTED']) },
  ];
  const sosColumns = [
    { key: 'reporterName', label: 'Pelapor', render: (row) => <>{row.reporterName}<br /><small>{row.reporterRole === 'driver' ? 'Driver' : 'Pelanggan'}</small></> },
    { key: 'publicId', label: 'Pesanan', render: (row) => row.publicId || 'Tanpa pesanan' },
    { key: 'location', label: 'Lokasi', render: (row) => row.latitude == null || row.longitude == null ? 'Tidak dibagikan' : `${row.latitude.toFixed(5)}, ${row.longitude.toFixed(5)}` },
    { key: 'status', label: 'Status', render: (row) => <><StatusBadge label={row.status} tone={row.status === 'OPEN' ? 'error' : 'info'} />{row.resolutionNote ? <><br /><small>{row.resolutionNote}</small></> : null}</> },
    { key: 'createdAt', label: 'Diterima', render: (row) => stamp(row.createdAt) },
    { key: 'actions', label: 'Tindak lanjut', render: (row) => caseActions(row, 'SOS', ['RESOLVED', 'CANCELLED']) },
  ];

  return <>
    <PageHeader screen={screen} title="Keluhan dan SOS" description="Tinjau laporan pengguna, catat tindak lanjut, dan beri pembaruan kepada pelapor." actions={<button type="button" className="btn btn-secondary btn-pill" onClick={reload} disabled={loading}>Muat ulang</button>} />
    <div className="page-actions" role="group" aria-label="Jenis antrean">
      <button type="button" className={queue === 'complaints' ? 'btn btn-primary' : 'btn btn-secondary'} aria-pressed={queue === 'complaints'} onClick={() => { setQueue('complaints'); setStatus(''); setActionError(''); }}>Keluhan</button>
      <button type="button" className={queue === 'sos' ? 'btn btn-primary' : 'btn btn-secondary'} aria-pressed={queue === 'sos'} onClick={() => { setQueue('sos'); setStatus(''); setActionError(''); }}>SOS</button>
    </div>
    <label className="field-group"><span className="field-label">Status</span><select className="field-select" value={status} onChange={(event) => setStatus(event.target.value)}><option value="">Semua status</option>{queue === 'complaints' ? <><option value="OPEN">Terbuka</option><option value="IN_PROGRESS">Diproses</option><option value="RESOLVED">Selesai</option><option value="CLOSED">Ditutup</option><option value="REJECTED">Ditolak</option></> : <><option value="OPEN">Terbuka</option><option value="ACKNOWLEDGED">Ditangani</option><option value="RESOLVED">Selesai</option><option value="CANCELLED">Dibatalkan</option></>}</select></label>
    {queue === 'sos' ? <p className="page-subtitle">SOS tercatat ke sistem dan antrean internal; laporan ini tidak otomatis menghubungi layanan darurat.</p> : null}
    {actionError ? <p role="alert" className="text-error">{actionError}</p> : null}
    <ResourceState loading={loading} error={error} reload={reload} />
    {!loading && !error ? <section className="card"><DataTable caption={queue === 'complaints' ? 'Antrean keluhan' : 'Antrean SOS'} columns={queue === 'complaints' ? complaintColumns : sosColumns} rows={rows} emptyMessage={queue === 'complaints' ? 'Belum ada keluhan pada filter ini.' : 'Belum ada laporan SOS pada filter ini.'} /></section> : null}
  </>;
}

export function AdminNotificationsPage({ screen }) {
  const { data, loading, error, reload } = useResource('/admin/notifications?limit=50');
  const rows = data?.data ?? [];
  return <><PageHeader screen={screen} title="Notifikasi Admin" description="Notifikasi akun Admin dari backend, termasuk pembaruan operasional." actions={<button className="btn btn-secondary btn-pill" onClick={reload} disabled={loading}>Muat ulang</button>} /><ResourceState loading={loading} error={error} reload={reload} />{!loading && !error ? <section className="card"><DataTable caption="Notifikasi Admin" columns={[{ key: 'title', label: 'Notifikasi', render: (row) => <><strong>{row.title}</strong><br /><span>{row.body || '—'}</span>{row.type === 'SOS_ALERT' && row.payload?.sosId ? <><br /><span>Referensi SOS #{row.payload.sosId}{row.payload.orderId ? ` · Pesanan #${row.payload.orderId}` : ''}</span></> : null}</> }, { key: 'type', label: 'Jenis' }, { key: 'createdAt', label: 'Waktu', render: (row) => stamp(row.createdAt) }, { key: 'readAt', label: 'Dibaca', render: (row) => row.readAt ? stamp(row.readAt) : 'Belum dibaca' }]} rows={rows} emptyMessage="Belum ada notifikasi untuk akun Admin ini." /></section> : null}</>;
}

export function AdminMerchantsPage({ screen }) {
  const { data, loading, error, reload } = useResource('/admin/merchants'); const [name, setName] = useState(''); const [busy, setBusy] = useState(false); const [actionError, setActionError] = useState('');
  async function create(event) { event.preventDefault(); setBusy(true); setActionError(''); try { await api.post('/admin/merchants', { name }); setName(''); reload(); } catch (err) { setActionError(err?.message || 'Merchant gagal ditambahkan.'); } finally { setBusy(false); } }
  async function toggle(row) { setActionError(''); try { await api.patch(`/admin/merchants/${row.id}`, { isActive: !row.isActive }); reload(); } catch (err) { setActionError(err?.message || 'Status merchant gagal diubah.'); } }
  const columns = [{ key: 'name', label: 'Merchant' }, { key: 'menuCount', label: 'Item menu' }, { key: 'createdAt', label: 'Terdaftar', render: (row) => stamp(row.createdAt) }, { key: 'isActive', label: 'Pemesanan', render: (row) => <button className="btn btn-secondary" type="button" onClick={() => toggle(row)}>{row.isActive ? 'Nonaktifkan' : 'Aktifkan'}</button> }];
  return <><PageHeader screen={screen} title="Manajemen Merchant" description="Kelola merchant yang tersimpan di backend. Aktivasi merchant belum mengaktifkan alur pemesanan makanan." actions={<button className="btn btn-secondary btn-pill" onClick={reload} disabled={loading}>Muat ulang</button>} /><form className="card monitoring-select-filters" onSubmit={create}><label className="field-group"><span className="field-label">Nama merchant baru</span><input className="field-input" value={name} onChange={(event) => setName(event.target.value)} required minLength={2} maxLength={160} /></label><button className="btn btn-primary" disabled={busy || !name.trim()}>Tambah merchant</button></form>{actionError ? <p role="alert" className="text-error">{actionError}</p> : null}<ResourceState loading={loading} error={error} reload={reload} />{!loading && !error ? <section className="card"><DataTable caption="Merchant" columns={columns} rows={data?.data ?? []} emptyMessage="Belum ada merchant." /></section> : null}</>;
}

export function AdminMenusPage({ screen }) {
  const merchantsResource = useResource('/admin/merchants'); const [merchantId, setMerchantId] = useState(''); const [name, setName] = useState(''); const [price, setPrice] = useState(''); const [busy, setBusy] = useState(false); const [actionError, setActionError] = useState('');
  const path = `/admin/menus?${queryString({ merchantId })}`; const menusResource = useResource(path); const merchants = merchantsResource.data?.data ?? [];
  async function create(event) { event.preventDefault(); setBusy(true); setActionError(''); try { await api.post('/admin/menus', { merchantId, name, price: Number(price), isAvailable: false }); setName(''); setPrice(''); menusResource.reload(); } catch (err) { setActionError(err?.message || 'Menu gagal ditambahkan.'); } finally { setBusy(false); } }
  async function toggle(row) { try { await api.patch(`/admin/menus/${row.id}`, { isAvailable: !row.isAvailable }); menusResource.reload(); } catch (err) { setActionError(err?.message || 'Status menu gagal diubah.'); } }
  const columns = [{ key: 'merchantName', label: 'Merchant' }, { key: 'name', label: 'Menu' }, { key: 'price', label: 'Harga', render: (row) => money(row.price) }, { key: 'isAvailable', label: 'Tersedia', render: (row) => <button type="button" className="btn btn-secondary" onClick={() => toggle(row)}>{row.isAvailable ? 'Nonaktifkan' : 'Aktifkan'}</button> }];
  return <><PageHeader screen={screen} title="Manajemen Menu Makanan" description="Kelola item dan harga menu tersimpan. Perubahan belum menerbitkan menu ke layanan pelanggan." actions={<button className="btn btn-secondary btn-pill" onClick={menusResource.reload} disabled={menusResource.loading}>Muat ulang</button>} /><form className="card monitoring-select-filters" onSubmit={create}><label className="field-group"><span className="field-label">Merchant</span><select className="field-select" value={merchantId} onChange={(event) => setMerchantId(event.target.value)} required><option value="">Pilih merchant</option>{merchants.map((merchant) => <option value={merchant.id} key={merchant.id}>{merchant.name}</option>)}</select></label><label className="field-group"><span className="field-label">Nama menu</span><input className="field-input" value={name} onChange={(event) => setName(event.target.value)} required minLength={2} maxLength={160} /></label><label className="field-group"><span className="field-label">Harga (Rp)</span><input className="field-input" type="number" min="0" step="1" value={price} onChange={(event) => setPrice(event.target.value)} required /></label><button className="btn btn-primary" disabled={busy || !merchantId}>Tambah item</button></form>{actionError ? <p role="alert" className="text-error">{actionError}</p> : null}<ResourceState loading={menusResource.loading || merchantsResource.loading} error={menusResource.error || merchantsResource.error} reload={menusResource.reload} />{!menusResource.loading && !menusResource.error ? <section className="card"><DataTable caption="Menu merchant" columns={columns} rows={menusResource.data?.data ?? []} emptyMessage="Belum ada item menu untuk merchant ini." /></section> : null}</>;
}

export function AdminPromotionsPage({ screen }) {
  const { data, loading, error, reload } = useResource('/admin/promotions');
  const [form, setForm] = useState({ code: '', title: '', terms: '', discountType: 'DISCOUNT', discountValue: '', minimumOrder: '0', usageLimit: '', serviceCodes: ['OJEK'], startsAt: '', endsAt: '' });
  const [editingId, setEditingId] = useState(null);
  const [busy, setBusy] = useState(false);
  const [actionError, setActionError] = useState('');
  const setField = (field, value) => setForm((current) => ({ ...current, [field]: value }));
  function resetForm() {
    setEditingId(null);
    setForm({ code: '', title: '', terms: '', discountType: 'DISCOUNT', discountValue: '', minimumOrder: '0', usageLimit: '', serviceCodes: ['OJEK'], startsAt: '', endsAt: '' });
  }
  function edit(row) {
    setEditingId(row.id);
    setForm({
      code: row.code, title: row.title, terms: row.terms || '', discountType: row.discountType || 'DISCOUNT',
      discountValue: String(row.discountValue ?? ''), minimumOrder: String(row.minimumOrder ?? 0),
      usageLimit: row.usageLimit == null ? '' : String(row.usageLimit), serviceCodes: row.serviceCodes ?? [],
      startsAt: row.startsAt ? (() => { const date = new Date(row.startsAt); date.setMinutes(date.getMinutes() - date.getTimezoneOffset()); return date.toISOString().slice(0, 16); })() : '',
      endsAt: row.endsAt ? (() => { const date = new Date(row.endsAt); date.setMinutes(date.getMinutes() - date.getTimezoneOffset()); return date.toISOString().slice(0, 16); })() : '',
    });
    setActionError('');
  }
  async function save(event) {
    event.preventDefault();
    setBusy(true);
    setActionError('');
    const payload = {
      code: form.code.trim().toUpperCase(), title: form.title.trim(), terms: form.terms.trim(),
      discountType: form.discountType, discountValue: Number(form.discountValue),
      minimumOrder: Number(form.minimumOrder || 0), usageLimit: form.usageLimit === '' ? null : Number(form.usageLimit),
      serviceCodes: form.serviceCodes,
      startsAt: form.startsAt ? new Date(form.startsAt).toISOString() : null,
      endsAt: form.endsAt ? new Date(form.endsAt).toISOString() : null,
    };
    try {
      if (editingId) await api.patch(`/admin/promotions/${editingId}`, payload);
      else await api.post('/admin/promotions', { ...payload, isActive: false });
      resetForm();
      reload();
    } catch (err) {
      setActionError(err?.message || 'Promo gagal disimpan.');
    } finally {
      setBusy(false);
    }
  }
  async function toggle(row) {
    setActionError('');
    try { await api.patch(`/admin/promotions/${row.id}`, { isActive: !row.isActive }); reload(); }
    catch (err) { setActionError(err?.message || 'Status promo gagal diubah.'); }
  }
  function toggleService(service) {
    setForm((current) => ({ ...current, serviceCodes: current.serviceCodes.includes(service) ? current.serviceCodes.filter((item) => item !== service) : [...current.serviceCodes, service] }));
  }
  const serviceNames = { OJEK: 'Ojek', MOBIL: 'Mobil', FOOD: 'Makanan', DELIVERY: 'Kirim Barang' };
  const columns = [
    { key: 'code', label: 'Kode' },
    { key: 'title', label: 'Promo', render: (row) => <><strong>{row.title}</strong><br /><span>{row.terms}</span></> },
    { key: 'discountValue', label: 'Diskon', render: (row) => row.discountType === 'PERCENT' ? `${Number(row.discountValue)}%` : money(row.discountValue) },
    { key: 'minimumOrder', label: 'Minimum', render: (row) => money(row.minimumOrder) },
    { key: 'serviceCodes', label: 'Layanan', render: (row) => (row.serviceCodes ?? []).map((service) => serviceNames[service] || service).join(', ') || 'Tidak diatur' },
    { key: 'usageLimit', label: 'Kuota', render: (row) => row.usageLimit == null ? `${row.usedCount ?? 0} digunakan · Tanpa batas` : `${row.usedCount ?? 0} / ${row.usageLimit}` },
    { key: 'endsAt', label: 'Berakhir', render: (row) => stamp(row.endsAt) },
    { key: 'actions', label: 'Aksi', render: (row) => <div className="promo-row-actions"><button className="btn btn-secondary" type="button" aria-label={`Ubah promo ${row.code}`} onClick={() => edit(row)}>Ubah</button><button className="btn btn-secondary" type="button" aria-label={`${row.isActive ? 'Nonaktifkan' : 'Aktifkan'} promo ${row.code}`} onClick={() => toggle(row)}>{row.isActive ? 'Nonaktifkan' : 'Aktifkan'}</button></div> },
  ];
  const discountMaximum = form.discountType === 'PERCENT' ? 100 : 20000;
  return <>
    <PageHeader screen={screen} title="Pengelolaan Promo" description="Atur nilai diskon, minimum transaksi, layanan, kuota, dan masa berlaku." actions={<button className="btn btn-secondary btn-pill" onClick={reload} disabled={loading}>Muat ulang</button>} />
    <form className="card promo-form" onSubmit={save}>
      <div className="promo-form-heading"><div><h2>{editingId ? 'Ubah aturan promo' : 'Buat promo'}</h2><p>Diskon ditanggung perusahaan dan tidak mengurangi pendapatan Driver atau Merchant.</p></div></div>
      <div className="promo-form-grid">
        <label className="field-group"><span className="field-label">Kode promo</span><input className="field-input" value={form.code} onChange={(event) => setField('code', event.target.value.toUpperCase())} required minLength={3} maxLength={40} pattern="[A-Z0-9_-]+" /></label>
        <label className="field-group"><span className="field-label">Nama promo</span><input className="field-input" value={form.title} onChange={(event) => setField('title', event.target.value)} required minLength={2} maxLength={160} /></label>
        <label className="field-group"><span className="field-label">Jenis diskon</span><select className="field-select" value={form.discountType} onChange={(event) => setField('discountType', event.target.value)}><option value="DISCOUNT">Nominal tetap</option><option value="PERCENT">Persentase</option></select></label>
        <label className="field-group"><span className="field-label">Nilai diskon{form.discountType === 'PERCENT' ? ' (%)' : ' (Rp)'}</span><input className="field-input" type="number" min="1" max={discountMaximum} step="1" value={form.discountValue} onChange={(event) => setField('discountValue', event.target.value)} required /><span className="field-help">Maksimal {form.discountType === 'PERCENT' ? '100%' : money(20000)}. Diskon akhir dibatasi Rp20.000.</span></label>
        <label className="field-group"><span className="field-label">Minimum transaksi (Rp)</span><input className="field-input" type="number" min="0" step="1" value={form.minimumOrder} onChange={(event) => setField('minimumOrder', event.target.value)} required /></label>
        <label className="field-group"><span className="field-label">Batas pemakaian</span><input className="field-input" type="number" min="0" step="1" value={form.usageLimit} onChange={(event) => setField('usageLimit', event.target.value)} placeholder="Tanpa batas" /><span className="field-help">Kosongkan untuk kuota global tanpa batas.</span></label>
        <label className="field-group"><span className="field-label">Mulai berlaku</span><input className="field-input" type="datetime-local" value={form.startsAt} onChange={(event) => setField('startsAt', event.target.value)} /></label>
        <label className="field-group"><span className="field-label">Berakhir</span><input className="field-input" type="datetime-local" value={form.endsAt} onChange={(event) => setField('endsAt', event.target.value)} /></label>
        <label className="field-group promo-terms"><span className="field-label">Ketentuan yang ditampilkan</span><textarea className="field-input" rows="2" value={form.terms} onChange={(event) => setField('terms', event.target.value)} required /></label>
        <fieldset className="promo-services"><legend className="field-label">Layanan yang berlaku</legend><div className="promo-service-options">{Object.entries(serviceNames).map(([service, label]) => <label className="promo-service-option" key={service}><input type="checkbox" checked={form.serviceCodes.includes(service)} onChange={() => toggleService(service)} /><span>{label}</span></label>)}</div></fieldset>
      </div>
      <div className="promo-form-footer"><p className="promo-rule-note">Minimum dihitung dari tarif untuk Ojek, Mobil, dan Kirim Barang; untuk Makanan dihitung dari subtotal menu. Masa berlaku dimulai pada waktu mulai dan berakhir sebelum waktu akhir.</p><div className="promo-form-actions">{editingId ? <button type="button" className="btn btn-secondary" onClick={resetForm} disabled={busy}>Batal ubah</button> : null}<button className="btn btn-primary" disabled={busy || form.serviceCodes.length === 0}>{busy ? 'Menyimpan…' : editingId ? 'Simpan perubahan' : 'Tambah promo'}</button></div></div>
    </form>
    {actionError ? <p role="alert" className="text-error">{actionError}</p> : null}
    <ResourceState loading={loading} error={error} reload={reload} />
    {!loading && !error ? <section className="card"><DataTable caption="Daftar promo" columns={columns} rows={data?.data ?? []} emptyMessage="Belum ada promo." /><p className="promo-rule-note">Aktivasi promo tidak membuka checkout. Pemesanan Makanan dan Kirim tetap mengikuti gate pilot.</p></section> : null}
  </>;
}
