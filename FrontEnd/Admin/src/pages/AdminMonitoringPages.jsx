import { useCallback, useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { api } from '../api/client';
import { DataTable } from '../components/DataTable';
import { StatusBadge } from '../components/StatusBadge';

const STATUS_META = {
  CREATED: { label: 'Dibuat (CREATED)', tone: 'neutral', dotClass: 'is-primary' },
  SEARCHING: { label: 'Mencari Driver (SEARCHING)', tone: 'info', dotClass: 'is-info' },
  ACCEPTED: { label: 'Diterima (ACCEPTED)', tone: 'info', dotClass: 'is-info' },
  MERCHANT_ACCEPTED: { label: 'Merchant menerima', tone: 'info', dotClass: 'is-info' },
  PREPARING: { label: 'Disiapkan Merchant', tone: 'info', dotClass: 'is-info' },
  READY_FOR_PICKUP: { label: 'Siap dijemput', tone: 'info', dotClass: 'is-info' },
  DRIVER_ASSIGNED: { label: 'Driver ditugaskan', tone: 'info', dotClass: 'is-info' },
  DRIVER_EN_ROUTE: { label: 'Menuju Jemput (DRIVER_EN_ROUTE)', tone: 'info', dotClass: 'is-info' },
  DRIVER_ARRIVED: { label: 'Driver Tiba (DRIVER_ARRIVED)', tone: 'info', dotClass: 'is-info' },
  PICKED_UP: { label: 'Sudah dijemput', tone: 'info', dotClass: 'is-info' },
  IN_TRANSIT: { label: 'Sedang diantar', tone: 'info', dotClass: 'is-info' },
  DELIVERED: { label: 'Terkirim (DELIVERED)', tone: 'success', dotClass: 'is-success' },
  IN_TRIP: { label: 'Dalam Perjalanan (IN_TRIP)', tone: 'info', dotClass: 'is-info' },
  COMPLETED: { label: 'Selesai (COMPLETED)', tone: 'success', dotClass: 'is-success' },
  CANCELLED: { label: 'Dibatalkan (CANCELLED)', tone: 'warning', dotClass: 'is-warning' },
  NO_DRIVER: { label: 'Tanpa Driver (NO_DRIVER)', tone: 'error', dotClass: 'is-error' },
  FAILED: { label: 'Gagal (FAILED)', tone: 'error', dotClass: 'is-error' },
};

function formatDateTime(value) {
  if (!value) return 'Tidak tersedia';
  const date = new Date(value);
  if (Number.isNaN(date.getTime())) return String(value);
  return new Intl.DateTimeFormat('id-ID', {
    dateStyle: 'medium',
    timeStyle: 'short',
  }).format(date);
}

function AdminPage({ screen, title, description, actions, children }) {
  return (
    <>
      <header className="page-header">
        <div>
          <div className="screen-label">
            <StatusBadge label="Data backend" tone="info" prefix="[API]" />
            <span>{screen.matrixAlias} · {screen.stitchId || 'Admin'} · {screen.row}/17</span>
          </div>
          <h1 className="page-title" tabIndex={-1}>{title}</h1>
          <p className="page-subtitle">{description}</p>
        </div>
        {actions ? <div className="page-actions">{actions}</div> : null}
      </header>
      {children}
    </>
  );
}

function EndpointNotAvailable({ title, endpoint }) {
  return (
    <section className="state-card state-gated" role="status">
      <StatusBadge label="Endpoint belum tersedia" tone="warning" prefix="[Backend]" />
      <h2>{title}</h2>
      <p>Backend belum menyediakan endpoint baca khusus untuk halaman ini.</p>
      <p><code>{endpoint}</code></p>
    </section>
  );
}

export function AdminDashboardPage({ screen }) {
  const today = new Date().toISOString().slice(0, 10);
  const [from, setFrom] = useState(today);
  const [to, setTo] = useState(today);
  const [appliedRange, setAppliedRange] = useState([today, today]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [dashboard, setDashboard] = useState(null);

  const loadDashboard = useCallback(async () => {
    setLoading(true);
    setError('');
    try {
      const start = new Date(`${appliedRange[0]}T00:00:00.000Z`);
      const end = new Date(`${appliedRange[1]}T00:00:00.000Z`);
      end.setUTCDate(end.getUTCDate() + 1);
      const params = new URLSearchParams({ from: start.toISOString(), to: end.toISOString() });
      const response = await api.get(`/admin/dashboard?${params.toString()}`);
      setDashboard(response?.data ?? null);
    } catch (err) {
      setError(err?.message || 'Gagal memuat ringkasan dashboard admin.');
    } finally {
      setLoading(false);
    }
  }, [appliedRange]);

  useEffect(() => {
    const timer = window.setTimeout(() => {
      loadDashboard();
    }, 0);
    return () => window.clearTimeout(timer);
  }, [loadDashboard]);

  const byStatus = dashboard?.byStatus ?? [];
  const byService = dashboard?.byService ?? [];

  return (
    <AdminPage
      screen={screen}
      title="Dashboard Operasional Admin"
      description="Pemantauan metrik harian, antrean verifikasi mitra, dan status pesanan aktif."
      actions={(
        <button type="button" className="btn btn-secondary btn-pill" onClick={loadDashboard} disabled={loading}>
          {loading ? 'Memuat...' : 'Muat Ulang'}
        </button>
      )}
    >
      {loading && !dashboard ? (
        <section className="state-card" role="status">
          <StatusBadge label="Memuat data" tone="info" />
          <h2>Memuat ringkasan operasional</h2>
          <p>Mengambil angka pesanan dan status terbaru dari backend.</p>
        </section>
      ) : null}

      {error ? (
        <section className="state-card state-error" role="alert">
          <StatusBadge label="Gagal memuat" tone="error" />
          <h2>Ringkasan dashboard tidak dapat dimuat</h2>
          <p>{error}</p>
          <button type="button" className="btn btn-primary" onClick={loadDashboard}>
            Coba Lagi
          </button>
        </section>
      ) : null}

      {dashboard ? (
        <>
          <form className="card monitoring-select-filters" onSubmit={(event) => { event.preventDefault(); setAppliedRange([from, to]); }}>
            <label className="field-group"><span className="field-label">Dari tanggal</span><input className="field-input" type="date" value={from} onChange={(event) => setFrom(event.target.value)} required /></label>
            <label className="field-group"><span className="field-label">Sampai tanggal</span><input className="field-input" type="date" value={to} onChange={(event) => setTo(event.target.value)} required /></label>
            <button type="submit" className="btn btn-primary" disabled={loading}>Terapkan</button>
          </form>
          <section className="stitch-kpi-grid" aria-label="Ringkasan metrik operasional">
            <article className="stitch-kpi-card">
              <span className="stitch-kpi-label">Total Pelanggan</span>
              <span className="stitch-kpi-value tabular-nums">{dashboard.totalCustomers ?? 0}</span>
              <span className="stitch-kpi-foot">Akun pelanggan terdaftar</span>
            </article>

            <article className="stitch-kpi-card">
              <span className="stitch-kpi-label">Driver Disetujui</span>
              <span className="stitch-kpi-value is-success tabular-nums">{dashboard.approvedDrivers ?? 0}</span>
              <span className="stitch-kpi-foot">Status verifikasi APPROVED</span>
            </article>

            <article className="stitch-kpi-card">
              <span className="stitch-kpi-label">Driver Online</span>
              <span className="stitch-kpi-value is-info tabular-nums">{dashboard.onlineDrivers ?? 0}</span>
              <span className="stitch-kpi-foot">Status ketersediaan ONLINE</span>
            </article>

            <article className="stitch-kpi-card">
              <span className="stitch-kpi-label">Antrean Verifikasi</span>
              <span className="stitch-kpi-value is-primary tabular-nums">{dashboard.pendingVerifications ?? 0}</span>
              <span className="stitch-kpi-foot">Driver berstatus PENDING</span>
            </article>

            <article className="stitch-kpi-card">
              <span className="stitch-kpi-label">Tunai Pending</span>
              <span className="stitch-kpi-value is-warning tabular-nums">{dashboard.cashPending ?? 0}</span>
              <span className="stitch-kpi-foot">Baca-saja · endpoint belum dibuka</span>
            </article>
          </section>

          <section className="stitch-dashboard-grid" aria-label="Antrean dan ringkasan status">
            <div className="stitch-panel-card">
              <div className="stitch-panel-head">
                <h2>Antrean &amp; Akses Operasional</h2>
                <StatusBadge label="Prioritas Harian" tone="info" />
              </div>

              <div className="stitch-queue-list">
                <div className="stitch-queue-item">
                  <div className="stitch-queue-copy">
                    <div className="stitch-queue-title-row">
                      <strong>Daftar Pemesanan &amp; Perjalanan</strong>
                      <StatusBadge label="Tersedia" tone="success" />
                    </div>
                    <p>Pantau pesanan Ojek dan Mobil aktif langsung dari database backend.</p>
                  </div>
                  <Link className="btn btn-primary btn-pill" to="/orders">Buka Pesanan</Link>
                </div>

                <div className="stitch-queue-item">
                  <div className="stitch-queue-copy">
                    <div className="stitch-queue-title-row">
                      <strong>Verifikasi Dokumen Driver</strong>
                      <StatusBadge label={`${dashboard.pendingVerifications ?? 0} menunggu`} tone="warning" />
                    </div>
                    <p>Pemeriksaan status dokumen dan kendaraan melalui antrean backend.</p>
                  </div>
                  <Link className="btn btn-secondary btn-pill" to="/drivers">Lihat Status</Link>
                </div>

                <div className="stitch-queue-item">
                  <div className="stitch-queue-copy">
                    <div className="stitch-queue-title-row">
                      <strong>Keluhan Pelanggan Terbuka</strong>
                    <StatusBadge label="Antrean" tone="info" />
                    </div>
                    <p>Tindak lanjut catatan resolusi tanpa mengubah nominal transaksi.</p>
                  </div>
                  <Link className="btn btn-secondary btn-pill" to="/complaints">Lihat Keluhan</Link>
                </div>
              </div>
            </div>

            <div className="stitch-panel-card">
              <div className="stitch-panel-head">
                <h2>Ringkasan Status Pesanan</h2>
                <span className="tabular-nums" style={{ fontSize: '0.8125rem', color: 'var(--color-text-secondary)' }}>
                  Total: {dashboard.totalOrders ?? 0}
                </span>
              </div>

              {byStatus.length === 0 ? (
                <p className="page-subtitle">Belum ada pesanan tercatat di database.</p>
              ) : (
                <div className="stitch-status-list">
                  {byStatus.map((row) => {
                    const meta = STATUS_META[row.status] || {
                      label: row.status,
                      dotClass: 'is-primary',
                    };
                    return (
                      <div className="stitch-status-row" key={row.status}>
                        <span className="stitch-status-name">
                          <span className={`stitch-dot ${meta.dotClass}`} aria-hidden="true" />
                          <span>{meta.label}</span>
                        </span>
                        <strong className="tabular-nums">{row.total}</strong>
                      </div>
                    );
                  })}
                </div>
              )}

              {byService.length > 0 ? (
                <div style={{ display: 'flex', flexWrap: 'wrap', gap: '8px' }}>
                  {byService.map((svc) => (
                    <StatusBadge
                      key={svc.serviceCode}
                      label={`${svc.serviceCode}: ${svc.total}`}
                      tone="neutral"
                    />
                  ))}
                </div>
              ) : null}

              <div className="stitch-note-box">
                Metrik komisi perusahaan &amp; analitik strategis tersedia khusus di Portal Manajer.
              </div>
            </div>
          </section>
        </>
      ) : null}
    </AdminPage>
  );
}

export function AdminCustomersPage({ screen }) {
  return (
    <AdminPage
      screen={screen}
      title="Daftar Pelanggan"
      description="Data pelanggan akan ditampilkan dari daftar pengguna Admin setelah endpoint tersedia."
    >
      <EndpointNotAvailable title="Daftar pelanggan belum diaktifkan" endpoint="GET /api/v1/admin/users?role=customer" />
    </AdminPage>
  );
}

export function AdminCustomerDetailPage({ screen }) {
  return (
    <AdminPage screen={screen} title="Detail Pelanggan" description="Detail ditampilkan hanya dari data yang dikirim backend.">
      <EndpointNotAvailable title="Detail pelanggan belum tersedia" endpoint="GET /api/v1/admin/users/:id" />
    </AdminPage>
  );
}

export function AdminDriversPage({ screen }) {
  return (
    <AdminPage
      screen={screen}
      title="Antrean Verifikasi Driver"
      description="Antrean verifikasi dimuat dari backend Admin setelah endpoint diaktifkan."
    >
      <EndpointNotAvailable title="Antrean verifikasi belum diaktifkan" endpoint="GET /api/v1/admin/driver-verifications" />
    </AdminPage>
  );
}

export function AdminDriverDetailPage({ screen }) {
  return (
    <AdminPage screen={screen} title="Verifikasi Dokumen Driver" description="Dokumen privat hanya dapat ditampilkan melalui endpoint backend yang berizin.">
      <EndpointNotAvailable title="Detail verifikasi belum tersedia" endpoint="GET /api/v1/admin/driver-verifications/:id" />
    </AdminPage>
  );
}

export function AdminOrdersPage({ screen }) {
  const [statusFilter, setStatusFilter] = useState('');
  const [serviceFilter, setServiceFilter] = useState('');
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [orders, setOrders] = useState([]);

  const loadOrders = useCallback(async () => {
    setLoading(true);
    setError('');
    try {
      const params = new URLSearchParams({ limit: '50' });
      if (statusFilter) params.set('status', statusFilter);
      if (serviceFilter) params.set('serviceCode', serviceFilter);
      const response = await api.get(`/admin/orders?${params.toString()}`);
      setOrders(Array.isArray(response?.data) ? response.data : []);
    } catch (err) {
      setError(err?.message || 'Gagal memuat daftar pesanan.');
    } finally {
      setLoading(false);
    }
  }, [statusFilter, serviceFilter]);

  useEffect(() => {
    const timer = window.setTimeout(() => {
      loadOrders();
    }, 0);
    return () => window.clearTimeout(timer);
  }, [loadOrders]);

  const columns = [
    {
      key: 'publicId',
      label: 'Kode Pesanan',
      render: (row) => <Link className="tabular-nums" to={`/orders/${row.id}`}>{row.publicId || row.id}</Link>,
    },
    {
      key: 'serviceCode',
      label: 'Layanan',
      render: (row) => <StatusBadge label={row.serviceCode || 'Tidak tersedia'} tone="neutral" />,
    },
    {
      key: 'status',
      label: 'Status',
      render: (row) => {
        const meta = STATUS_META[row.status] || { label: row.status || 'Tidak tersedia', tone: 'neutral' };
        return <StatusBadge label={meta.label} tone={meta.tone} />;
      },
    },
    {
      key: 'route',
      label: 'Rute',
      render: (row) => (
        <span>
          {row.pickupAddress || 'Titik jemput'} -&gt; {row.destinationAddress || 'Tujuan'}
        </span>
      ),
    },
    {
      key: 'orderedAt',
      label: 'Waktu Pesan',
      render: (row) => <span className="tabular-nums">{formatDateTime(row.orderedAt || row.createdAt)}</span>,
    },
  ];

  return (
    <AdminPage
      screen={screen}
      title="Daftar Pemesanan & Perjalanan"
      description="Pemantauan pesanan langsung dari endpoint backend Admin."
      actions={(
        <button type="button" className="btn btn-secondary btn-pill" onClick={loadOrders} disabled={loading}>
          {loading ? 'Memuat...' : 'Muat Ulang'}
        </button>
      )}
    >
      <section className="card" aria-label="Filter daftar pesanan">
        <div className="monitoring-select-filters">
          <label className="field-group" htmlFor="adm-order-status">
            <span className="field-label">Filter Status</span>
            <select
              id="adm-order-status"
              className="field-select"
              value={statusFilter}
              onChange={(event) => setStatusFilter(event.target.value)}
            >
              <option value="">Semua Status</option>
              {Object.entries(STATUS_META).map(([value, meta]) => (
                <option key={value} value={value}>{meta.label}</option>
              ))}
            </select>
          </label>

          <label className="field-group" htmlFor="adm-order-service">
            <span className="field-label">Filter Layanan</span>
            <select
              id="adm-order-service"
              className="field-select"
              value={serviceFilter}
              onChange={(event) => setServiceFilter(event.target.value)}
            >
              <option value="">Semua Layanan</option>
              <option value="OJEK">Ojek (OJEK)</option>
              <option value="MOBIL">Mobil (MOBIL)</option>
            </select>
          </label>
        </div>
      </section>

      {loading ? (
        <section className="state-card" role="status">
          <StatusBadge label="Memuat data" tone="info" />
          <h2>Memuat daftar pemesanan</h2>
          <p>Menghubungi endpoint /admin/orders.</p>
        </section>
      ) : null}

      {error ? (
        <section className="state-card state-error" role="alert">
          <StatusBadge label="Gagal memuat" tone="error" />
          <h2>Daftar pesanan gagal dimuat</h2>
          <p>{error}</p>
          <button type="button" className="btn btn-primary" onClick={loadOrders}>
            Coba Lagi
          </button>
        </section>
      ) : null}

      {!loading && !error ? (
        <section className="card" aria-label="Tabel pemesanan">
          <DataTable
            caption="Daftar pemesanan dan perjalanan"
            columns={columns}
            rows={orders}
            emptyMessage="Belum ada pesanan yang sesuai dengan filter saat ini."
          />
        </section>
      ) : null}
    </AdminPage>
  );
}

export function AdminOrderDetailPage({ screen }) {
  return (
    <AdminPage screen={screen} title="Detail Pemesanan" description="Detail dan pelacakan hanya ditampilkan dari respons backend.">
      <EndpointNotAvailable title="Detail pemesanan belum tersedia" endpoint="GET /api/v1/admin/orders/:id" />
    </AdminPage>
  );
}

export function AdminReportsPage({ screen }) {
  return (
    <AdminPage screen={screen} title="Laporan Operasional Admin" description="Laporan diambil dari backend sesuai rentang yang disetujui.">
      <EndpointNotAvailable title="Laporan operasional belum diaktifkan" endpoint="GET /api/v1/admin/reports/:type" />
    </AdminPage>
  );
}

export function AdminCashPaymentsPage({ screen }) {
  return (
    <AdminPage screen={screen} title="Pembayaran Tunai" description="Data pembayaran akan ditampilkan dari endpoint backend Admin.">
      <EndpointNotAvailable title="Daftar pembayaran tunai belum diaktifkan" endpoint="GET /api/v1/admin/payments" />
    </AdminPage>
  );
}
