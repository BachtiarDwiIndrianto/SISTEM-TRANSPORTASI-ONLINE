import { Link } from 'react-router-dom';
import { Breadcrumbs, PageHeader, SectionHeader } from '../components/PagePrimitives';
import { EmptyState, GatedFeatureNotice, ReadOnlyNotice } from '../components/StateViews';
import { StatusBadge } from '../components/StatusBadge';

export function ManagerCustomerAnalyticsPage() {
  return (
    <>
      <Breadcrumbs items={[{ label: 'Analisis Pelanggan (TBD TD-23)' }]} />
      <PageHeader
        eyebrow="MGR-005 · Analisis pelanggan"
        title="Analisis Pelanggan"
        description="Analisis yang diizinkan mengikuti batas data dan keputusan yang berlaku. Jenis metrik dan sumber agregat belum ditetapkan."
        actions={<StatusBadge label="Pratinjau lokal" tone="neutral" prefix="[DEMO]" />}
      />

      <ReadOnlyNotice
        title="Analisis tanpa akses perubahan"
        description="Manager hanya memantau. Screen ini tidak mengubah akun, pesanan, pembayaran, atau data pelanggan dan tidak menampilkan identitas pribadi."
      />

      <section className="content-section" aria-labelledby="customer-readiness-title">
        <SectionHeader
          title="Kesiapan analisis pelanggan"
          description="Matrix mencatat MGR-005 sebagai analisis yang diizinkan dengan batas data dan decision gate tetap berlaku."
          titleId="customer-readiness-title"
        />
        <GatedFeatureNotice
          gateId="TD-23"
          title="Definisi dan sumber analisis belum tersedia"
          description="KPI, sumber data, periode, dan strategi agregasi perlu ditetapkan sebelum analisis pelanggan dapat disajikan. Filter, timezone, dan kategori analisis tidak diasumsikan."
        />
        <EmptyState
          title="Analisis pelanggan belum tersedia"
          description="DEMO tidak memakai data pelanggan atau transaksi nyata maupun fixture pelanggan. Ketiadaan data bukan nilai nol atau ukuran aktivitas pelanggan."
        />
      </section>

      <section className="content-section" aria-labelledby="customer-export-title">
        <SectionHeader
          title="Ketersediaan ekspor"
          description="Unduhan CSV bergantung pada dataset agregat, definisi yang disetujui, izin, dan batas privasi."
          titleId="customer-export-title"
          actions={(
            <button
              type="button"
              className="btn btn-secondary"
              disabled
              aria-describedby="customer-export-status"
            >
              Ekspor CSV
            </button>
          )}
        />
        <p id="customer-export-status" className="page-subtitle">
          Ekspor belum tersedia: tidak ada dataset agregat pelanggan dari sumber yang disetujui; definisi metrik, sumber, periode, dan kolom masih menunggu TD-23; permission ekspor TD-10/TD-29 serta autentikasi dan authorization runtime belum tersedia. Field yang diizinkan privasi belum ditetapkan; PII pelanggan tidak dimuat atau diekspor.
        </p>
      </section>

      <section className="content-section" aria-labelledby="customer-financial-gates-title">
        <SectionHeader
          title="Batas informasi finansial"
          description="Screen ini tidak menyimpulkan nilai transaksi atau status pelunasan dari data pelanggan."
          titleId="customer-financial-gates-title"
        />
        <GatedFeatureNotice
          gateId="TD-14 / TD-15"
          title="Informasi pembayaran dan pendapatan tetap ditahan"
          description="Konfirmasi pelunasan Tunai dan formula komisi atau pendapatan belum disahkan. Tidak ada status lunas atau nilai finansial yang ditampilkan."
        />
      </section>

      <p className="demo-footnote">
        Navigasi pratinjau: <Link to="/dashboard">kembali ke Dashboard Manajer</Link>.
      </p>
    </>
  );
}
