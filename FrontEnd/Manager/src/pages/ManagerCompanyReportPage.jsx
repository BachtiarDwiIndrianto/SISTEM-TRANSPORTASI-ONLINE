import { Link } from 'react-router-dom';
import { Breadcrumbs, PageHeader, SectionHeader } from '../components/PagePrimitives';
import { EmptyState, GatedFeatureNotice, ReadOnlyNotice } from '../components/StateViews';
import { StatusBadge } from '../components/StatusBadge';

export function ManagerCompanyReportPage() {
  return (
    <>
      <Breadcrumbs items={[{ label: 'Laporan Perusahaan' }]} />
      <PageHeader
        eyebrow="MGR-007 · Laporan read-only"
        title="Laporan Perusahaan"
        description="Data laporan perusahaan belum tersedia pada pratinjau lokal. Tidak ada data bisnis yang dimuat atau dihitung."
        actions={<StatusBadge label="Pratinjau lokal" tone="neutral" prefix="[DEMO]" />}
      />

      <ReadOnlyNotice
        title="Akses Manager hanya baca"
        description="Halaman ini hanya menjelaskan status ketersediaan laporan. Tidak ada perubahan data atau transaksi."
      />

      <section className="content-section" aria-labelledby="company-readiness-title">
        <SectionHeader
          title="Kesiapan laporan"
          description="Data dan definisi laporan belum tersedia untuk ditampilkan di mode DEMO."
          titleId="company-readiness-title"
        />
        <GatedFeatureNotice
          gateId="TD-10 / TD-29 / TD-23"
          title="Data dan definisi laporan belum ditetapkan"
          description="Akses data agregat dan definisi laporan tetap mengikuti keputusan yang berlaku. Status ini tidak mengaktifkan akses data atau operasi apa pun."
        />
        <EmptyState
          title="Laporan perusahaan belum tersedia"
          description="Pratinjau DEMO tidak memuat data perusahaan. Data yang belum tersedia bukan berarti nilai bisnis nol."
        />
      </section>

      <section className="content-section" aria-labelledby="company-export-title">
        <SectionHeader
          title="Ketersediaan ekspor"
          description="Kebijakan mendukung ekspor CSV secara bersyarat setelah data dan akses disetujui."
          titleId="company-export-title"
          actions={(
            <button
              type="button"
              className="btn btn-secondary"
              disabled
              aria-describedby="company-export-status"
            >
              Ekspor CSV
            </button>
          )}
        />
        <p id="company-export-status" className="page-subtitle">
          Ekspor belum tersedia: belum ada sumber atau dataset laporan perusahaan yang disetujui; definisi laporan, KPI, periode, timezone, agregasi, dan kolom belum ditetapkan (TD-23). Permission ekspor TD-10/TD-29 serta autentikasi dan authorization TD-09/TD-26 belum operasional. Cakupan field dan dasar privasi juga belum disetujui.
        </p>
      </section>

      <p className="demo-footnote">
        Navigasi pratinjau: <Link to="/dashboard">kembali ke Dashboard Manajer</Link>.
      </p>
    </>
  );
}
