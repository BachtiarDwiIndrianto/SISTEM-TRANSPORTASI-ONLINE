import { Link } from 'react-router-dom';
import { DataTable } from '../components/DataTable';
import {
  Breadcrumbs,
  PageHeader,
  SectionHeader,
  SummaryCard,
} from '../components/PagePrimitives';
import {
  EmptyState,
  GatedFeatureNotice,
  ReadOnlyNotice,
} from '../components/StateViews';
import { StatusBadge } from '../components/StatusBadge';
import { MANAGER_ROUTES } from '../routes/managerRoutes';

const PREVIEW_MODULES = MANAGER_ROUTES.filter(
  (screen) => screen.inShell && screen.path && screen.path !== '/dashboard'
);

function getModuleStatus(screen) {
  if (screen.code === 'MGR-005') return { label: 'Gated · metrik belum tersedia', tone: 'warning' };
  if (screen.code === 'MGR-006') return { label: 'Gated · data finansial belum tersedia', tone: 'warning' };
  if (screen.code === 'MGR-007') return { label: 'Gated · ekspor nonaktif', tone: 'warning' };
  return { label: 'Route pratinjau · konten placeholder', tone: 'info' };
}

export function ManagerDashboardPage() {
  const columns = [
    { key: 'code', label: 'Kode screen' },
    { key: 'title', label: 'Screen Manager' },
    {
      key: 'previewStatus',
      label: 'Status pratinjau',
      render: (screen) => {
        const status = getModuleStatus(screen);
        return <StatusBadge label={status.label} tone={status.tone} />;
      },
    },
    {
      key: 'path',
      label: 'Navigasi',
      render: (screen) => (
        <Link
          to={screen.path}
          aria-label={`Buka pratinjau: ${screen.title}`}
          className="dashboard-module-link"
        >
          Buka pratinjau
        </Link>
      ),
    },
  ];

  return (
    <>
      <Breadcrumbs />

      <PageHeader
        eyebrow="Ringkasan Manager · Pratinjau lokal"
        title="Dashboard Manajer (Read-Only)"
        description="Ringkasan kesiapan sumber data, status modul, dan batas akses. Tidak ada metrik bisnis yang dimuat pada mode DEMO."
        actions={<StatusBadge label="Pratinjau lokal" tone="neutral" prefix="[DEMO]" />}
      />

      <ReadOnlyNotice
        title="Pemantauan tanpa perubahan data"
        description="Dashboard ini hanya membantu meninjau ketersediaan halaman dan sumber data. Tidak ada aksi operasional atau mutasi bisnis."
      />

      <section className="content-section" aria-labelledby="system-readiness-title">
        <SectionHeader
          title="Kesiapan sistem dan data"
          description="Status berikut menjelaskan batas pratinjau, bukan indikator performa bisnis."
          titleId="system-readiness-title"
        />
        <div className="summary-grid">
          <SummaryCard
            label="Mode aplikasi"
            value="DEMO lokal"
            detail="Interaksi dan navigasi berjalan di browser ini."
            tone="info"
          />
          <SummaryCard
            label="Sumber data operasional"
            value="Belum tersedia"
            detail="Tidak ada backend, API, database, atau data live."
            tone="warning"
          />
          <SummaryCard
            label="Autentikasi dan sesi"
            value="Belum tersedia"
            detail="Pratinjau tidak memverifikasi identitas atau membuat sesi."
            tone="warning"
          />
          <SummaryCard
            label="Metrik bisnis"
            value="Tidak dimuat"
            detail="Tidak ada fixture KPI atau angka transaksi pada Dashboard."
            tone="neutral"
          />
        </div>
      </section>

      <section className="content-section" aria-labelledby="operations-data-title">
        <SectionHeader
          title="Ringkasan operasional"
          description="Sesuai ruang lingkup Manager, ringkasan operasional memerlukan sumber agregat dan definisi yang disahkan."
          titleId="operations-data-title"
        />
        <EmptyState
          title="Data operasional belum tersedia"
          description="Belum ada sumber agregat lokal untuk perjalanan, layanan, Driver, atau pelanggan. Tidak ada angka atau tren yang ditampilkan sebagai data nyata."
        />
      </section>

      <section className="content-section" aria-labelledby="module-access-title">
        <SectionHeader
          title="Modul Manager pada pratinjau"
          description="Tautan berikut membuka route registry yang tersedia. Route dapat dibuka tanpa autentikasi karena aplikasi ini hanya pratinjau lokal."
          titleId="module-access-title"
        />
        <DataTable
          caption="Screen Manager yang dapat dibuka pada pratinjau lokal"
          columns={columns}
          rows={PREVIEW_MODULES}
          emptyMessage="Belum ada route modul untuk ditampilkan."
        />
      </section>

      <section className="content-section" aria-labelledby="locked-features-title">
        <SectionHeader
          title="Fitur yang masih mengikuti decision gate"
          description="Gate tetap terkunci sampai keputusan dan sumber data terkait disahkan."
          titleId="locked-features-title"
        />
        <div className="dashboard-gate-grid">
          <GatedFeatureNotice
            gateId="TD-23"
            title="Analisis pelanggan"
            description="Definisi metrik dan sumber agregat belum tersedia."
          />
          <GatedFeatureNotice
            gateId="TD-14 / TD-15"
            title="Laporan pendapatan"
            description="Aturan pelunasan dan komisi belum disahkan; nilai finansial tidak dihitung."
          />
          <GatedFeatureNotice
            gateId="TD-10 / TD-29"
            title="Ekspor laporan perusahaan"
            description="Ekspor tetap nonaktif dan tidak menghasilkan berkas."
          />
        </div>
      </section>
    </>
  );
}
