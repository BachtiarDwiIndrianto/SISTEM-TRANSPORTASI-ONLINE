import { Link } from 'react-router-dom';
import { Breadcrumbs, PageHeader, SectionHeader } from '../components/PagePrimitives';
import { EmptyState, GatedFeatureNotice, ReadOnlyNotice } from '../components/StateViews';
import { StatusBadge } from '../components/StatusBadge';

export function ManagerDriverAnalyticsPage() {
  return (
    <>
      <Breadcrumbs items={[{ label: 'Analisis Driver' }]} />
      <PageHeader
        eyebrow="MGR-004 · Analisis agregat"
        title="Analisis Driver"
        description="Analisis read-only pada tingkat agregat untuk ruang lingkup Manager. Cakupan Matrix terkait MF-04, MF-05, dan MF-06."
        actions={<StatusBadge label="Pratinjau lokal" tone="neutral" prefix="[DEMO]" />}
      />

      <ReadOnlyNotice
        title="Analisis tanpa akses perubahan"
        description="Manager hanya memantau. Halaman ini tidak mengubah data Driver, penugasan, layanan, pesanan, maupun status operasional."
      />

      <section className="content-section" aria-labelledby="driver-readiness-title">
        <SectionHeader
          title="Kesiapan data analisis Driver"
          description="Matrix menetapkan analisis Driver secara agregat dalam batas MF-04, MF-05, dan MF-06."
          titleId="driver-readiness-title"
        />
        <GatedFeatureNotice
          gateId="TD-23"
          title="Definisi metrik dan agregasi belum tersedia"
          description="Metrik, formula, sumber data, periode, timezone, filter, dan strategi agregasi menunggu penetapan resmi. Tidak ada ranking, skor, tingkat penyelesaian, pembatalan, produktivitas, atau tren yang ditampilkan."
        />
        <EmptyState
          title="Data agregat Driver belum tersedia"
          description="DEMO tidak memakai data Driver nyata, perjalanan nyata, atau fixture performa. Tidak adanya data pada halaman ini bukan nilai nol dan bukan penilaian terhadap Driver."
        />
      </section>

      <section className="content-section" aria-labelledby="driver-export-title">
        <SectionHeader
          title="Ketersediaan ekspor"
          description="Unduhan CSV mengikuti kesiapan data agregat, definisi analisis, dan izin akses."
          titleId="driver-export-title"
          actions={(
            <button
              type="button"
              className="btn btn-secondary"
              disabled
              aria-describedby="driver-export-status"
            >
              Ekspor CSV
            </button>
          )}
        />
        <p id="driver-export-status" className="page-subtitle">
          Ekspor belum tersedia: belum ada dataset agregat Driver dari sumber yang disetujui; definisi metrik dan kolom masih menunggu TD-23; permission ekspor TD-10/TD-29 serta autentikasi dan authorization runtime belum tersedia.
        </p>
      </section>

      <section className="content-section" aria-labelledby="driver-financial-gates-title">
        <SectionHeader
          title="Batas informasi finansial"
          description="Informasi yang memerlukan keputusan pembayaran atau formula finansial tidak disimpulkan dari aktivitas Driver."
          titleId="driver-financial-gates-title"
        />
        <GatedFeatureNotice
          gateId="TD-14 / TD-15"
          title="Pelunasan, pendapatan, dan komisi tidak tersedia"
          description="Konfirmasi pelunasan Tunai dan formula komisi atau pendapatan Driver tetap menunggu persetujuan. Tidak ada status lunas maupun nilai finansial yang ditampilkan."
        />
      </section>

      <p className="demo-footnote">
        Navigasi pratinjau: <Link to="/dashboard">kembali ke Dashboard Manajer</Link>.
      </p>
    </>
  );
}
