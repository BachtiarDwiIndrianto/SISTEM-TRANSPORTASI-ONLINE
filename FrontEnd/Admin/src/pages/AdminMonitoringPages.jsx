import { useMemo, useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import { DataTable } from '../components/DataTable';
import { FilterToolbar } from '../components/FilterToolbar';
import { ModalDialog } from '../components/ModalDialog';
import { EmptyState, NoResultsState } from '../components/StateViews';
import { StatusBadge } from '../components/StatusBadge';
import {
  ADMIN_DEMO_CASH_PAYMENTS,
  ADMIN_DEMO_CUSTOMERS,
  ADMIN_DEMO_DRIVERS,
  ADMIN_DEMO_ORDERS,
} from '../demo/adminDemoFixtures';

function ScreenHeader({ screen, description, actions }) {
  return (
    <header className="page-header">
      <div>
        <div className="demo-screen-label">
          <StatusBadge label="Fixture sintetis lokal" tone="warning" prefix="[DEMO]" />
          <span>{screen.matrixAlias} · {screen.stitchId || 'ID Stitch tidak dicantumkan'} · {screen.row}/17</span>
        </div>
        <h1 className="page-title" tabIndex={-1}>{screen.path === '/dashboard' ? 'Dashboard Operasional Admin' : screen.title.replace(/^ADM-\d+ · /, '')}</h1>
        <p className="page-subtitle">{description}</p>
      </div>
      {actions ? <div className="page-actions">{actions}</div> : null}
    </header>
  );
}

function DemoInfoButton({ title, children }) {
  const [open, setOpen] = useState(false);
  return (
    <>
      <button type="button" className="btn btn-secondary" onClick={() => setOpen(true)}>
        Batas data DEMO
      </button>
      <ModalDialog isOpen={open} title={title} onClose={() => setOpen(false)}>
        <p className="page-subtitle">{children}</p>
      </ModalDialog>
    </>
  );
}

function MonitoringFilters({ config, search, onSearch, filters, onFilter, onReset }) {
  return (
    <section className="monitoring-filter-layout" aria-label={`Filter DEMO · ${config.title}`}>
      <FilterToolbar
        searchId={`search-${config.id}`}
        searchLabel={`Cari ${config.searchLabel} · DEMO`}
        searchValue={search}
        onSearchChange={onSearch}
        onReset={onReset}
        placeholder={`Cari ${config.searchLabel.toLowerCase()} demonstrasi...`}
      />
      {config.filterFields?.length ? (
        <div className="card monitoring-select-filters">
          {config.filterFields.map((field) => (
            <label className="field-group" htmlFor={`${config.id}-${field.key}`} key={field.key}>
              <span className="field-label">{field.label} · DEMO</span>
              <select
                className="field-select"
                id={`${config.id}-${field.key}`}
                value={filters[field.key] || 'Semua'}
                onChange={(event) => onFilter(field.key, event.target.value)}
              >
                <option>Semua</option>
                {[...new Set(config.rows.map((row) => row[field.key]))].map((value) => (
                  <option key={value} value={value}>{value}</option>
                ))}
              </select>
            </label>
          ))}
        </div>
      ) : null}
    </section>
  );
}

function AdminMonitoringListPage({ screen, config }) {
  const [search, setSearch] = useState('');
  const [filters, setFilters] = useState({});
  const normalizedSearch = search.trim().toLocaleLowerCase('id');
  const rows = useMemo(() => config.rows.filter((row) => {
    const matchesSearch = !normalizedSearch || config.searchFields
      .map((key) => row[key])
      .join(' ')
      .toLocaleLowerCase('id')
      .includes(normalizedSearch);
    const matchesFilters = config.filterFields?.every((field) =>
      !filters[field.key] || filters[field.key] === 'Semua' || row[field.key] === filters[field.key]
    ) ?? true;
    return matchesSearch && matchesFilters;
  }), [config, filters, normalizedSearch]);

  function resetFilters() {
    setSearch('');
    setFilters({});
  }

  return (
    <>
      <ScreenHeader
        screen={screen}
        description={`${config.description} Semua isi tabel adalah fixture sintetis DEMO, bukan catatan operasional.`}
        actions={<DemoInfoButton title={`Cakupan DEMO · ${config.title}`}>{config.boundary}</DemoInfoButton>}
      />
      <MonitoringFilters
        config={config}
        search={search}
        onSearch={setSearch}
        filters={filters}
        onFilter={(key, value) => setFilters((current) => ({ ...current, [key]: value }))}
        onReset={resetFilters}
      />
      <section className="inventory-section" aria-label={`Tabel ${config.title} DEMO`}>
        <div className="inventory-heading">
          <div>
            <h2>{config.tableTitle}</h2>
            <p className="page-subtitle">DEMO · Hasil berasal dari fixture lokal dan tidak dapat diubah.</p>
          </div>
          <StatusBadge label={`${rows.length} baris fixture`} tone="info" prefix="[DEMO]" />
        </div>
        {config.rows.length === 0 ? (
          <EmptyState title="DEMO · Fixture belum tersedia" description="Daftar fixture lokal untuk screen ini kosong." />
        ) : rows.length === 0 ? (
          <NoResultsState query={search || Object.values(filters).filter(Boolean).join(', ')} onReset={resetFilters} />
        ) : (
          <DataTable
            caption={`DEMO · ${config.tableTitle}`}
            columns={config.columns}
            rows={rows}
            emptyMessage="DEMO · Tidak ada baris fixture."
          />
        )}
      </section>
    </>
  );
}

function DetailField({ label, children }) {
  return <div><dt>{label}</dt><dd>{children}</dd></div>;
}

function DemoDetails({ screen, title, fields, children, backTo, backLabel, description }) {
  return (
    <>
      <ScreenHeader
        screen={screen}
        description={description}
        actions={<Link className="btn btn-ghost" to={backTo}>{backLabel}</Link>}
      />
      <section className="monitoring-detail-grid">
        <article className="card monitoring-detail-card" aria-labelledby="monitoring-detail-heading">
          <div className="inventory-heading">
            <h2 id="monitoring-detail-heading">{title}</h2>
            <StatusBadge label="Informasi contoh" tone="warning" prefix="[DEMO]" />
          </div>
          <dl className="profile-details">{fields.map((field) => <DetailField key={field.label} label={field.label}>{field.value}</DetailField>)}</dl>
        </article>
        {children}
      </section>
      <p className="demo-footnote">DEMO · Detail ini memakai fixture lokal saja. Tidak ada aksi operasional atau data sensitif.</p>
    </>
  );
}

function MissingDemoRecord({ screen, parameter, backTo, backLabel }) {
  return (
    <>
      <ScreenHeader screen={screen} description={`DEMO · Parameter route ${parameter} tidak memiliki fixture yang cocok.`} />
      <EmptyState
        title="Fixture detail tidak ditemukan"
        description="Route tetap tersedia, tetapi parameter ini tidak mewakili record nyata dan tidak ada data detail yang ditampilkan."
      />
      <Link className="btn btn-ghost monitoring-back-link" to={backTo}>{backLabel}</Link>
    </>
  );
}

const CUSTOMER_CONFIG = {
  id: 'customers',
  title: 'Daftar Pelanggan',
  tableTitle: 'Pelanggan DEMO',
  searchLabel: 'nama atau ID pelanggan',
  description: 'Daftar pelanggan sintetis untuk pemeriksaan layout dan filter.',
  boundary: 'Nama dan status merupakan contoh sintetis. Tidak ada email, nomor telepon, alamat, atau data pribadi.',
  rows: ADMIN_DEMO_CUSTOMERS,
  searchFields: ['id', 'name', 'status'],
  filterFields: [{ key: 'status', label: 'Status contoh' }],
  columns: [
    { key: 'id', label: 'ID DEMO' },
    { key: 'name', label: 'Nama tampilan', render: (row) => <Link className="inventory-link" to={`/customers/${row.id}`}>{row.name}</Link> },
    { key: 'status', label: 'Status contoh', render: (row) => <StatusBadge label={row.status} tone="info" prefix="[DEMO]" /> },
    { key: 'scope', label: 'Jenis data', render: (row) => `DEMO · ${row.scope}` },
  ],
};

const DRIVER_CONFIG = {
  id: 'drivers',
  title: 'Antrean Verifikasi & Driver',
  tableTitle: 'Antrean driver DEMO',
  searchLabel: 'nama atau ID driver',
  description: 'Antrean sintetis untuk menunjukkan daftar dan status contoh.',
  boundary: 'Nama dan antrean bukan data driver nyata. Berkas tidak tersedia; tidak ada unggah, pemeriksaan, keputusan, atau perubahan status.',
  rows: ADMIN_DEMO_DRIVERS,
  searchFields: ['id', 'name', 'queue'],
  filterFields: [{ key: 'queue', label: 'Status antrean' }],
  columns: [
    { key: 'id', label: 'ID DEMO' },
    { key: 'name', label: 'Nama tampilan', render: (row) => <Link className="inventory-link" to={`/drivers/${row.id}`}>{row.name}</Link> },
    { key: 'queue', label: 'Antrean', render: (row) => <StatusBadge label={row.queue} tone="warning" prefix="[DEMO]" /> },
    { key: 'documentState', label: 'Dokumen', render: () => 'DEMO · Placeholder, tanpa berkas' },
  ],
};

const ORDER_CONFIG = {
  id: 'orders',
  title: 'Daftar Pemesanan & Perjalanan',
  tableTitle: 'Pemesanan DEMO',
  searchLabel: 'ID atau layanan pesanan',
  description: 'Daftar pesanan sintetis dengan status contoh dan tanpa data lokasi.',
  boundary: 'Semua ID, layanan, dan status adalah fixture DEMO. Tidak ada perubahan pesanan, GPS, peta, koordinat, atau pelacakan aktual.',
  rows: ADMIN_DEMO_ORDERS,
  searchFields: ['id', 'service', 'status'],
  filterFields: [{ key: 'status', label: 'Status pesanan' }, { key: 'service', label: 'Layanan' }],
  columns: [
    { key: 'id', label: 'ID DEMO', render: (row) => <Link className="inventory-link" to={`/orders/${row.id}`}>{row.id}</Link> },
    { key: 'service', label: 'Layanan contoh' },
    { key: 'status', label: 'Status contoh', render: (row) => <StatusBadge label={row.status} tone="info" prefix="[DEMO]" /> },
  ],
};

const PAYMENT_CONFIG = {
  id: 'payments',
  title: 'Daftar Pembayaran Tunai',
  tableTitle: 'Pembayaran tunai DEMO',
  searchLabel: 'ID pembayaran atau pesanan',
  description: 'Daftar pembayaran tunai sintetis tanpa nilai uang atau komisi.',
  boundary: 'ID dan status merupakan contoh. Nilai nominal tidak ditetapkan. Tidak ada pelunasan, perubahan status, komisi, atau penyelesaian transaksi.',
  rows: ADMIN_DEMO_CASH_PAYMENTS,
  searchFields: ['id', 'orderId', 'status'],
  filterFields: [{ key: 'status', label: 'Status contoh' }],
  columns: [
    { key: 'id', label: 'ID DEMO' },
    { key: 'orderId', label: 'ID pesanan DEMO', render: (row) => <Link className="inventory-link" to={`/orders/${row.orderId}`}>{row.orderId}</Link> },
    { key: 'status', label: 'Status tunai', render: (row) => <StatusBadge label={row.status} tone="warning" prefix="[DEMO]" /> },
    { key: 'amount', label: 'Nominal', render: () => 'DEMO · Tidak ditetapkan' },
  ],
};

export function AdminDashboardPage({ screen }) {
  const summaries = [
    { label: 'Pelanggan sintetis', count: ADMIN_DEMO_CUSTOMERS.length, to: '/customers' },
    { label: 'Antrean driver sintetis', count: ADMIN_DEMO_DRIVERS.length, to: '/drivers' },
    { label: 'Pesanan sintetis', count: ADMIN_DEMO_ORDERS.length, to: '/orders' },
    { label: 'Pembayaran tunai sintetis', count: ADMIN_DEMO_CASH_PAYMENTS.length, to: '/payments' },
  ];
  return (
    <>
      <ScreenHeader
        screen={screen}
        description="Ringkasan jumlah baris fixture lokal. Angka hanya menghitung contoh sintetis, bukan KPI atau performa operasional."
        actions={<DemoInfoButton title="Cakupan dashboard DEMO">Semua angka dihitung dari fixture lokal yang terlihat pada halaman terkait. Angka tidak menggambarkan volume bisnis, performa, atau aktivitas aktual.</DemoInfoButton>}
      />
      <section className="stat-grid" aria-label="Jumlah fixture sintetis DEMO">
        {summaries.map((summary) => (
          <Link className="monitoring-summary-link" key={summary.to} to={summary.to}>
            <article className="card monitoring-summary-card">
              <p>{summary.label} · DEMO</p>
              <strong>{summary.count} <span>baris fixture</span></strong>
              <span className="inventory-link">Buka daftar DEMO</span>
            </article>
          </Link>
        ))}
      </section>
      <section className="card monitoring-source-note" aria-label="Sumber ringkasan">
        <StatusBadge label="Read-only" tone="info" prefix="[DEMO]" />
        <p>Ringkasan ini hanya mencerminkan empat array fixture di source lokal. Tidak ada pelanggan, driver, pesanan, transaksi, atau data lokasi nyata.</p>
      </section>
      <div className="monitoring-quick-links" aria-label="Screen monitoring DEMO">
        <Link className="btn btn-secondary" to="/reports">Buka laporan fixture DEMO</Link>
        <Link className="btn btn-ghost" to="/notifications">Buka notifikasi DEMO</Link>
      </div>
    </>
  );
}

export function AdminCustomersPage({ screen }) {
  return <AdminMonitoringListPage screen={screen} config={CUSTOMER_CONFIG} />;
}

export function AdminCustomerDetailPage({ screen }) {
  const { userId } = useParams();
  const customer = ADMIN_DEMO_CUSTOMERS.find((item) => item.id === userId);
  if (!customer) return <MissingDemoRecord screen={screen} parameter="userId" backTo="/customers" backLabel="Daftar pelanggan DEMO" />;
  return (
    <DemoDetails
      screen={screen}
      title="Profil sintetis DEMO"
      description="Informasi terbatas untuk contoh detail. Data kontak dan identitas pribadi tidak tersedia."
      backTo="/customers"
      backLabel="Kembali ke pelanggan DEMO"
      fields={[
        { label: 'ID fixture', value: customer.id },
        { label: 'Nama tampilan', value: customer.name },
        { label: 'Status contoh', value: <StatusBadge label={customer.status} tone="info" prefix="[DEMO]" /> },
        { label: 'Cakupan', value: `DEMO · ${customer.scope}` },
        { label: 'Kontak / alamat', value: 'Tidak disediakan pada fixture' },
      ]}
    />
  );
}

export function AdminDriversPage({ screen }) {
  return <AdminMonitoringListPage screen={screen} config={DRIVER_CONFIG} />;
}

export function AdminDriverDetailPage({ screen }) {
  const { driverId } = useParams();
  const driver = ADMIN_DEMO_DRIVERS.find((item) => item.id === driverId);
  if (!driver) return <MissingDemoRecord screen={screen} parameter="driverId" backTo="/drivers" backLabel="Antrean driver DEMO" />;
  const documentRows = [
    { id: 'DEMO-DOC-IDENTITY', type: 'Identitas', note: 'DEMO · Placeholder, tanpa dokumen' },
    { id: 'DEMO-DOC-VEHICLE', type: 'Kendaraan', note: 'DEMO · Placeholder, tanpa dokumen' },
  ];
  return (
    <DemoDetails
      screen={screen}
      title="Dokumen dan kendaraan DEMO"
      description="Metadata placeholder untuk pemeriksaan tata letak. Tidak ada foto atau dokumen identitas."
      backTo="/drivers"
      backLabel="Kembali ke antrean driver DEMO"
      fields={[
        { label: 'ID fixture', value: driver.id },
        { label: 'Nama tampilan', value: driver.name },
        { label: 'Antrean contoh', value: <StatusBadge label={driver.queue} tone="warning" prefix="[DEMO]" /> },
        { label: 'Kendaraan', value: 'DEMO · Jenis dan nomor tidak ditetapkan' },
      ]}
    >
      <article className="card monitoring-detail-card" aria-label="Daftar placeholder dokumen DEMO">
        <div className="inventory-heading"><h2>Metadata dokumen</h2><StatusBadge label="Tidak ada berkas" tone="neutral" prefix="[DEMO]" /></div>
        <DataTable caption="DEMO · Placeholder metadata dokumen" columns={[{ key: 'type', label: 'Jenis contoh' }, { key: 'note', label: 'Ketersediaan' }]} rows={documentRows} />
      </article>
    </DemoDetails>
  );
}

export function AdminOrdersPage({ screen }) {
  return <AdminMonitoringListPage screen={screen} config={ORDER_CONFIG} />;
}

export function AdminOrderDetailPage({ screen }) {
  const { orderId } = useParams();
  const order = ADMIN_DEMO_ORDERS.find((item) => item.id === orderId);
  if (!order) return <MissingDemoRecord screen={screen} parameter="orderId" backTo="/orders" backLabel="Daftar pesanan DEMO" />;
  const stages = order.stages.map((label, index) => ({ id: `${order.id}-STAGE-${index + 1}`, step: `Tahap contoh ${index + 1}`, status: `DEMO · ${label}` }));
  return (
    <DemoDetails
      screen={screen}
      title="Ringkasan pesanan DEMO"
      description="Tahapan statis untuk ilustrasi status. Tidak menggunakan GPS, peta, koordinat, atau lokasi aktual."
      backTo="/orders"
      backLabel="Kembali ke pesanan DEMO"
      fields={[
        { label: 'ID fixture', value: order.id },
        { label: 'Layanan contoh', value: order.service },
        { label: 'Status contoh', value: <StatusBadge label={order.status} tone="info" prefix="[DEMO]" /> },
        { label: 'Lokasi / posisi', value: 'Tidak tersedia pada pratinjau DEMO' },
      ]}
    >
      <article className="card monitoring-detail-card" aria-label="Tahapan pesanan DEMO">
        <div className="inventory-heading"><h2>Tahapan status</h2><StatusBadge label="Ilustrasi statis" tone="warning" prefix="[DEMO]" /></div>
        <DataTable caption="DEMO · Tahapan status pesanan sintetis" columns={[{ key: 'step', label: 'Tahap' }, { key: 'status', label: 'Keterangan' }]} rows={stages} />
      </article>
    </DemoDetails>
  );
}

export function AdminReportsPage({ screen }) {
  const reportRows = [
    { id: 'DEMO-REPORT-CUSTOMERS', area: 'DEMO · Pelanggan', count: ADMIN_DEMO_CUSTOMERS.length, source: 'ADMIN_DEMO_CUSTOMERS' },
    { id: 'DEMO-REPORT-DRIVERS', area: 'DEMO · Driver', count: ADMIN_DEMO_DRIVERS.length, source: 'ADMIN_DEMO_DRIVERS' },
    { id: 'DEMO-REPORT-ORDERS', area: 'DEMO · Pemesanan', count: ADMIN_DEMO_ORDERS.length, source: 'ADMIN_DEMO_ORDERS' },
    { id: 'DEMO-REPORT-PAYMENTS', area: 'DEMO · Pembayaran tunai', count: ADMIN_DEMO_CASH_PAYMENTS.length, source: 'ADMIN_DEMO_CASH_PAYMENTS' },
  ];
  return (
    <>
      <ScreenHeader screen={screen} description="Ringkasan hitungan baris dari fixture lokal. Bukan laporan bisnis atau statistik operasional." actions={<DemoInfoButton title="Metode hitung laporan DEMO">Setiap angka adalah panjang array fixture sintetis pada source. Tidak ada periode laporan, nominal, proyeksi, ekspor, atau agregasi data nyata.</DemoInfoButton>} />
      <section className="inventory-section" aria-label="Ringkasan laporan fixture DEMO">
        <div className="inventory-heading"><div><h2>Jumlah baris fixture</h2><p className="page-subtitle">DEMO · Angka berikut hanya menghitung isi lokal untuk screen ini.</p></div><StatusBadge label="Sumber sintetis" tone="warning" prefix="[DEMO]" /></div>
        <DataTable caption="DEMO · Hitungan baris sumber fixture lokal" columns={[{ key: 'area', label: 'Kelompok contoh' }, { key: 'count', label: 'Jumlah fixture DEMO', numeric: true }, { key: 'source', label: 'Sumber lokal' }]} rows={reportRows} />
      </section>
      <p className="demo-footnote">DEMO · Tidak ada ekspor atau klaim performa bisnis.</p>
    </>
  );
}

export function AdminCashPaymentsPage({ screen }) {
  return <AdminMonitoringListPage screen={screen} config={PAYMENT_CONFIG} />;
}
