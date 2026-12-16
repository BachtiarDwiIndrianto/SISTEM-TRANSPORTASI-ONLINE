import { useMemo, useState } from 'react';
import { DataTable } from '../components/DataTable';
import { FilterToolbar } from '../components/FilterToolbar';
import { GatedNotice, EmptyState, NoResultsState } from '../components/StateViews';
import { ModalDialog } from '../components/ModalDialog';
import { StatusBadge } from '../components/StatusBadge';
import {
  ADMIN_DEMO_COMPLAINTS,
  ADMIN_DEMO_MENUS,
  ADMIN_DEMO_MERCHANTS,
  ADMIN_DEMO_PROMOTIONS,
  ADMIN_DEMO_SERVICES,
} from '../demo/adminDemoFixtures';

const merchantById = new Map(ADMIN_DEMO_MERCHANTS.map((merchant) => [merchant.id, merchant]));
const serviceById = new Map(ADMIN_DEMO_SERVICES.map((service) => [service.id, service]));
const PROMO_RULE_LABELS = {
  eligibility: 'Kelayakan',
  benefit: 'Manfaat',
  period: 'Periode',
  quota: 'Kuota',
  stacking: 'Penggunaan bersamaan',
  redemption: 'Penukaran',
};

function GatedScreenHeader({ screen, title, description, gateId, gateTitle, gateDescription }) {
  return (
    <>
      <header className="page-header">
        <div>
          <div className="demo-screen-label">
            <StatusBadge label="DEMO · Read-only" tone="info" prefix="[DEMO]" />
            <span>{screen.matrixAlias} · {screen.stitchId} · {screen.row}/17</span>
          </div>
          <h1 className="page-title" tabIndex={-1}>{title}</h1>
          <p className="page-subtitle">{description}</p>
        </div>
      </header>
      <GatedNotice gateId={gateId} title={gateTitle} description={gateDescription} />
    </>
  );
}

function FixtureStatus({ value, tone }) {
  const statusTone = tone || (value === 'BELUM DITETAPKAN' ? 'warning' : 'info');
  return <StatusBadge label={value} tone={statusTone} prefix="[DEMO]" />;
}

function GatedInformationButton({ title, children }) {
  const [open, setOpen] = useState(false);
  return (
    <>
      <button type="button" className="btn btn-secondary" onClick={() => setOpen(true)}>
        Batas DEMO dan gate
      </button>
      <ModalDialog isOpen={open} title={title} onClose={() => setOpen(false)}>
        <p className="page-subtitle">{children}</p>
      </ModalDialog>
    </>
  );
}

function GatedListPage({ screen, config }) {
  const [search, setSearch] = useState('');
  const [filters, setFilters] = useState({});
  const [selected, setSelected] = useState(null);
  const normalizedSearch = search.trim().toLocaleLowerCase('id');
  const rows = useMemo(() => config.rows.filter((row) => {
    const searchText = config.searchFields.map((field) => row[field] ?? '').join(' ').toLocaleLowerCase('id');
    const matchesSearch = !normalizedSearch || searchText.includes(normalizedSearch);
    const matchesFilters = config.filterFields.every((field) => !filters[field.key] || filters[field.key] === 'Semua' || row[field.key] === filters[field.key]);
    return matchesSearch && matchesFilters;
  }), [config, filters, normalizedSearch]);

  function reset() {
    setSearch('');
    setFilters({});
  }

  const columns = config.renderAction
    ? [...config.columns, {
      key: 'detail',
      label: 'Informasi DEMO',
      render: (row) => <button type="button" className="btn btn-ghost gated-detail-button" onClick={() => setSelected(row)}>{config.actionLabel}</button>,
    }]
    : config.columns;

  return (
    <>
      <GatedScreenHeader {...config.header} screen={screen} />
      <GatedInformationButton title={config.gateModalTitle}>{config.gateModalDescription}</GatedInformationButton>
      <section className="gated-filter-layout" aria-label={`Pencarian dan filter DEMO · ${config.title}`}>
        <FilterToolbar
          searchId={`search-${config.id}`}
          searchLabel={`Cari ${config.searchLabel} · DEMO`}
          searchValue={search}
          onSearchChange={setSearch}
          onReset={reset}
          placeholder={`Cari ${config.searchLabel.toLowerCase()}...`}
        />
        {config.filterFields.length > 0 ? (
          <div className="card gated-filter-selects">
            {config.filterFields.map((field) => (
              <label className="field-group" htmlFor={`${config.id}-${field.key}`} key={field.key}>
                <span className="field-label">{field.label} · DEMO</span>
                <select
                  id={`${config.id}-${field.key}`}
                  className="field-select"
                  value={filters[field.key] || 'Semua'}
                  onChange={(event) => setFilters((current) => ({ ...current, [field.key]: event.target.value }))}
                >
                  <option>Semua</option>
                  {[...new Set(config.rows.map((row) => row[field.key]))].map((value) => <option key={value}>{value}</option>)}
                </select>
              </label>
            ))}
          </div>
        ) : null}
      </section>
      <section className="inventory-section" aria-label={`Daftar ${config.title} DEMO`}>
        <div className="inventory-heading">
          <div>
            <h2>{config.tableTitle}</h2>
            <p className="page-subtitle">DEMO · Data fixture sintetis. Tidak ada perubahan operasional.</p>
          </div>
          <StatusBadge label={`${rows.length} fixture`} tone="info" prefix="[DEMO]" />
        </div>
        {config.rows.length === 0 ? (
          <EmptyState title="DEMO · Fixture belum tersedia" description="Belum ada data contoh lokal untuk daftar ini." />
        ) : rows.length === 0 ? (
          <NoResultsState query={search || Object.values(filters).filter(Boolean).join(', ')} onReset={reset} />
        ) : (
          <DataTable caption={`DEMO · ${config.tableTitle}`} columns={columns} rows={rows} emptyMessage="DEMO · Tidak ada fixture." />
        )}
      </section>
      {selected ? (
        <ModalDialog isOpen title={config.detailTitle(selected)} onClose={() => setSelected(null)}>
          {config.renderDetail(selected)}
        </ModalDialog>
      ) : null}
    </>
  );
}

const SERVICE_CONFIG = {
  id: 'services-pricing',
  title: 'Layanan & Tarif',
  tableTitle: 'Layanan resmi · tarif DEMO',
  searchLabel: 'nama layanan',
  rows: ADMIN_DEMO_SERVICES,
  searchFields: ['id', 'name'],
  filterFields: [],
  header: {
    title: 'Layanan & Tarif',
    description: 'Empat layanan resmi ditampilkan sebagai metadata. Nilai dan formula tarif tidak disajikan sebelum disahkan.',
    gateId: 'TD-11 · D-25 · CR001-TBD-02 · TD-15 / D-17',
    gateTitle: 'Pengaturan tarif dan komisi masih terkunci',
    gateDescription: 'Nilai tarif, komponen/formula, dan komisi berstatus BELUM DITETAPKAN. Screen ini tidak menghitung atau menyimpan nilai.',
  },
  gateModalTitle: 'Gate layanan dan tarif DEMO',
  gateModalDescription: 'TD-11/D-25 menahan formula dan perubahan tarif Ojek/Mobil. Tarif Makanan/Kirim juga belum ditetapkan. TD-15 menahan formula komisi. Tidak tersedia aksi simpan atau terbitkan.',
  columns: [
    { key: 'id', label: 'ID fixture' },
    { key: 'name', label: 'Layanan resmi', render: (row) => `DEMO · ${row.name}` },
    { key: 'tariff', label: 'Nilai tarif', render: (row) => <FixtureStatus value={row.tariff} /> },
    { key: 'formula', label: 'Formula / komponen', render: (row) => <FixtureStatus value={row.formula} /> },
    { key: 'commission', label: 'Komisi', render: (row) => <FixtureStatus value={row.commission} /> },
  ],
};

const COMPLAINT_CONFIG = {
  id: 'complaints',
  title: 'Antrean Keluhan',
  tableTitle: 'Keluhan sintetis DEMO',
  searchLabel: 'ID, kategori, atau ringkasan keluhan',
  rows: ADMIN_DEMO_COMPLAINTS,
  searchFields: ['id', 'category', 'status', 'summary'],
  filterFields: [{ key: 'category', label: 'Kategori contoh' }, { key: 'status', label: 'Status contoh' }],
  header: {
    title: 'Antrean Keluhan',
    description: 'Daftar ilustratif tanpa identitas pelapor, kontak, atau rincian kasus nyata.',
    gateId: 'TD-21 · D-24 · TD-29',
    gateTitle: 'Proses penanganan keluhan belum terintegrasi',
    gateDescription: 'Kategori dan status pada daftar ini hanya nilai contoh. Alur, kepemilikan, status resmi, SLA, lampiran, audit, dan permission belum diaktifkan.',
  },
  gateModalTitle: 'Gate keluhan DEMO',
  gateModalDescription: 'TD-21/TD-29 masih membatasi detail penerimaan dan tindak lanjut. Tidak tersedia aksi balas, selesai, hapus, atau ubah status.',
  columns: [
    { key: 'id', label: 'ID fixture' },
    { key: 'category', label: 'Kategori contoh', render: (row) => <FixtureStatus value={row.category} tone="info" /> },
    { key: 'status', label: 'Status contoh', render: (row) => <FixtureStatus value={row.status} /> },
    { key: 'summary', label: 'Ringkasan generik', render: (row) => `DEMO · ${row.summary}` },
  ],
};

const MERCHANT_CONFIG = {
  id: 'merchants',
  title: 'Manajemen Merchant',
  tableTitle: 'Merchant fiktif DEMO',
  searchLabel: 'nama, ID, atau kategori merchant',
  rows: ADMIN_DEMO_MERCHANTS,
  searchFields: ['id', 'name', 'category', 'status'],
  filterFields: [{ key: 'category', label: 'Kategori contoh' }],
  header: {
    title: 'Manajemen Merchant',
    description: 'Profil merchant rekaan untuk ilustrasi relasi dengan menu Makanan.',
    gateId: 'CR001-TBD-01, 02, 08..11',
    gateTitle: 'Siklus Merchant masih terkunci',
    gateDescription: 'Onboarding, operasi, fase aktivasi, pembayaran, dan siklus Merchant/Makanan belum ditetapkan. Tidak ada pendaftaran, verifikasi, persetujuan, penolakan, atau pengubahan.',
  },
  gateModalTitle: 'Gate Merchant DEMO',
  gateModalDescription: 'Merchant pada daftar merupakan nama rekaan. Status operasional berisi BELUM DITETAPKAN. Tidak ada portal Merchant atau tindakan onboarding.',
  renderAction: true,
  actionLabel: 'Lihat detail DEMO',
  detailTitle: (row) => `${row.name} · detail DEMO`,
  renderDetail: (row) => (
    <dl className="profile-details gated-detail-fields">
      <div><dt>ID fixture</dt><dd>{row.id}</dd></div>
      <div><dt>Nama rekaan</dt><dd>{row.name}</dd></div>
      <div><dt>Kategori contoh</dt><dd>{row.category}</dd></div>
      <div><dt>Status</dt><dd><FixtureStatus value={row.status} /></dd></div>
      <div><dt>Keterangan</dt><dd>DEMO · {row.description}</dd></div>
    </dl>
  ),
  columns: [
    { key: 'id', label: 'ID fixture' },
    { key: 'name', label: 'Nama merchant rekaan' },
    { key: 'category', label: 'Kategori contoh' },
    { key: 'status', label: 'Status contoh', render: (row) => <FixtureStatus value={row.status} /> },
  ],
};

const MENU_CONFIG = {
  id: 'menus',
  title: 'Manajemen Menu Makanan',
  tableTitle: 'Menu sintetis DEMO',
  searchLabel: 'nama, ID, atau merchant menu',
  rows: ADMIN_DEMO_MENUS,
  searchFields: ['id', 'name', 'merchantId', 'category', 'description'],
  filterFields: [{ key: 'merchantId', label: 'Merchant fixture' }, { key: 'category', label: 'Kategori contoh' }],
  header: {
    title: 'Manajemen Menu Makanan',
    description: 'Menu fiktif terhubung ke merchant fixture. Harga ditampilkan sebagai ilustrasi, bukan harga resmi.',
    gateId: 'CR001-TBD-01, 02, 08..11',
    gateTitle: 'Pengelolaan menu belum dibuka untuk operasi',
    gateDescription: 'Model Merchant, katalog, lifecycle makanan, harga resmi, dan fase aktivasi tetap gated. Tidak ada tambah, ubah, hapus, atau publikasi menu.',
  },
  gateModalTitle: 'Gate menu DEMO',
  gateModalDescription: 'Semua nama, kategori, deskripsi, dan nominal adalah ilustrasi. Harga tidak menyatakan harga resmi, ketersediaan, atau katalog Merchant.',
  renderAction: true,
  actionLabel: 'Lihat detail DEMO',
  detailTitle: (row) => `${row.name} · detail DEMO`,
  renderDetail: (row) => {
    const merchant = merchantById.get(row.merchantId);
    return (
      <dl className="profile-details gated-detail-fields">
        <div><dt>ID menu</dt><dd>{row.id}</dd></div>
        <div><dt>Nama menu rekaan</dt><dd>{row.name}</dd></div>
        <div><dt>Merchant fixture</dt><dd>{merchant ? `${merchant.name} (${merchant.id})` : 'BELUM DITETAPKAN'}</dd></div>
        <div><dt>Kategori contoh</dt><dd>{row.category}</dd></div>
        <div><dt>Deskripsi ilustrasi</dt><dd>{row.description}</dd></div>
        <div><dt>Harga ilustrasi</dt><dd>DEMO · {row.examplePrice} · BUKAN HARGA RESMI</dd></div>
      </dl>
    );
  },
  columns: [
    { key: 'id', label: 'ID fixture' },
    { key: 'name', label: 'Nama menu rekaan' },
    { key: 'merchantId', label: 'Merchant fixture', render: (row) => merchantById.get(row.merchantId)?.name || 'BELUM DITETAPKAN' },
    { key: 'category', label: 'Kategori contoh' },
    { key: 'description', label: 'Deskripsi ilustrasi' },
    { key: 'examplePrice', label: 'Harga ilustrasi', render: (row) => `DEMO · ${row.examplePrice} · bukan harga resmi` },
  ],
};

const PROMOTION_CONFIG = {
  id: 'promotions',
  title: 'Pengelolaan Promo',
  tableTitle: 'Promo ilustratif DEMO',
  searchLabel: 'ID, nama, layanan, atau merchant promo',
  rows: ADMIN_DEMO_PROMOTIONS.map((promo) => ({
    ...promo,
    serviceName: serviceById.get(promo.serviceId)?.name || 'BELUM DITETAPKAN',
    merchantName: promo.merchantId ? merchantById.get(promo.merchantId)?.name || 'BELUM DITETAPKAN' : 'Tidak terkait merchant · DEMO',
    scope: promo.merchantId
      ? `${serviceById.get(promo.serviceId)?.name || 'BELUM DITETAPKAN'} · ${merchantById.get(promo.merchantId)?.name || 'BELUM DITETAPKAN'}`
      : serviceById.get(promo.serviceId)?.name || 'BELUM DITETAPKAN',
  })),
  searchFields: ['id', 'name', 'serviceName', 'merchantName', 'scope'],
  filterFields: [{ key: 'scope', label: 'Referensi layanan / merchant' }],
  header: {
    title: 'Pengelolaan Promo',
    description: 'Daftar promo dan aturan ilustratif. Status aktif dan ketentuan resmi tidak disimpulkan.',
    gateId: 'CR001-TBD-07 · CR001-TBD-08 · TD-29',
    gateTitle: 'Aturan dan aktivasi promo tetap terkunci',
    gateDescription: 'Kelayakan, manfaat, periode, kuota, stacking, redemption, pembatalan, dan permission berstatus BELUM DITETAPKAN.',
  },
  gateModalTitle: 'Gate Promo DEMO',
  gateModalDescription: 'Promo hanya mereferensikan fixture layanan atau merchant. Tidak ada klaim promo aktif, benefit, aturan, redemption, atau tanggal berlaku.',
  renderAction: true,
  actionLabel: 'Lihat aturan DEMO',
  detailTitle: (row) => `${row.name} · aturan DEMO`,
  renderDetail: (row) => (
    <div className="gated-promo-detail">
      <p className="page-subtitle">DEMO · Referensi: {row.scope}</p>
      <dl className="profile-details gated-detail-fields">
        {Object.entries(row.rules).map(([key, value]) => <div key={key}><dt>{PROMO_RULE_LABELS[key] || key}</dt><dd><FixtureStatus value={value} /></dd></div>)}
        <div><dt>Status operasional</dt><dd><FixtureStatus value={row.operationalStatus} /></dd></div>
      </dl>
    </div>
  ),
  columns: [
    { key: 'id', label: 'ID fixture' },
    { key: 'name', label: 'Nama promo ilustratif', render: (row) => `DEMO · ${row.name}` },
    { key: 'scope', label: 'Referensi fixture', render: (row) => `DEMO · ${row.scope}` },
    { key: 'operationalStatus', label: 'Status operasional', render: (row) => <FixtureStatus value={row.operationalStatus} /> },
  ],
};

export function AdminServicesPricingPage({ screen }) {
  return <GatedListPage screen={screen} config={SERVICE_CONFIG} />;
}

export function AdminComplaintsPage({ screen }) {
  return <GatedListPage screen={screen} config={COMPLAINT_CONFIG} />;
}

export function AdminMerchantsPage({ screen }) {
  return <GatedListPage screen={screen} config={MERCHANT_CONFIG} />;
}

export function AdminMenusPage({ screen }) {
  return <GatedListPage screen={screen} config={MENU_CONFIG} />;
}

export function AdminPromotionsPage({ screen }) {
  return <GatedListPage screen={screen} config={PROMOTION_CONFIG} />;
}
