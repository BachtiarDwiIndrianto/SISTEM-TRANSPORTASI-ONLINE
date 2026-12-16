import { Link } from 'react-router-dom';
import { Breadcrumbs, PageHeader, SectionHeader } from '../components/PagePrimitives';
import { EmptyState, GatedFeatureNotice, ReadOnlyNotice } from '../components/StateViews';
import { StatusBadge } from '../components/StatusBadge';

export function ManagerOperationsAnalyticsPage() {
  return (
    <>
      <Breadcrumbs items={[{ label: 'Analisis Operasional & Perjalanan' }]} />
      <PageHeader
        eyebrow="MGR-003 · Analisis agregat"
        title="Analisis Operasional & Perjalanan"
        description="Ruang analisis read-only untuk layanan dan perjalanan. Metrik belum ditampilkan karena definisi dan sumber agregatnya belum ditetapkan."
        actions={<StatusBadge label="Pratinjau lokal" tone="neutral" prefix="[DEMO]" />}
      />

      <ReadOnlyNotice
        title="Analisis hanya baca"
        description="Halaman ini tidak mengubah pesanan, perjalanan, pembayaran, layanan, atau pengaturan operasional. Tidak ada data bisnis yang dimuat dalam mode DEMO."
      />

      <section className="content-section" aria-labelledby="operations-readiness-title">
        <SectionHeader
          title="Kesiapan data analisis"
          description="Cakupan screen mengikuti Matrix: analisis agregat layanan dan perjalanan."
          titleId="operations-readiness-title"
        />
        <GatedFeatureNotice
          gateId="TD-23"
          title="Definisi analisis belum ditetapkan"
          description="KPI, formula, sumber data, periode, filter, timezone, dan strategi agregasi menunggu persetujuan. Tidak ada angka, grafik, tren, atau data perjalanan yang ditampilkan."
        />
        <EmptyState
          title="Data agregat belum tersedia"
          description="Mode DEMO tidak menggunakan data transaksi atau perjalanan nyata maupun fixture yang menyerupai hasil operasional."
        />
      </section>

      <section className="content-section" aria-labelledby="operations-export-title">
        <SectionHeader
          title="Ketersediaan ekspor"
          description="Unduhan CSV mengikuti kesiapan data, definisi analisis, dan izin akses."
          titleId="operations-export-title"
          actions={(
            <button
              type="button"
              className="btn btn-secondary"
              disabled
              aria-describedby="operations-export-status"
            >
              Ekspor CSV
            </button>
          )}
        />
        <p id="operations-export-status" className="page-subtitle">
          Ekspor belum tersedia: belum ada dataset operasional dari sumber yang disetujui; definisi KPI, sumber, periode, timezone, dan agregasi masih menunggu TD-23; permission ekspor TD-10/TD-29 serta autentikasi dan authorization runtime belum tersedia.
        </p>
      </section>

      <section className="content-section" aria-labelledby="operations-gates-title">
        <SectionHeader
          title="Batas interpretasi operasional"
          description="Status perjalanan tidak menyatakan pelunasan atau nilai finansial."
          titleId="operations-gates-title"
        />
        <GatedFeatureNotice
          gateId="TD-14 / TD-15"
          title="Informasi pembayaran dan pendapatan tetap ditahan"
          description="Konfirmasi pembayaran Tunai dan formula komisi atau pendapatan belum disahkan. Screen ini tidak menyajikan status lunas, tarif, komisi, maupun nilai pendapatan."
        />
      </section>

      <p className="demo-footnote">
        Navigasi pratinjau: <Link to="/dashboard">kembali ke Dashboard Manajer</Link>.
      </p>
    </>
  );
}
