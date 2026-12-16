import { Link } from 'react-router-dom';
import { Breadcrumbs, PageHeader, SectionHeader } from '../components/PagePrimitives';
import { EmptyState, GatedFeatureNotice, ReadOnlyNotice } from '../components/StateViews';
import { StatusBadge } from '../components/StatusBadge';

export function ManagerRevenueReportPage() {
  return (
    <>
      <Breadcrumbs items={[{ label: 'Laporan Pendapatan' }]} />
      <PageHeader
        eyebrow="MGR-006 · Laporan read-only"
        title="Laporan Pendapatan"
        description="Data laporan pendapatan belum tersedia pada pratinjau lokal. Tidak ada nilai finansial yang dimuat atau dihitung."
        actions={<StatusBadge label="Pratinjau lokal" tone="neutral" prefix="[DEMO]" />}
      />

      <ReadOnlyNotice
        title="Akses Manager hanya baca"
        description="Halaman ini tidak mengonfirmasi pembayaran, merekonsiliasi transaksi, mengubah data, atau mengekspor laporan."
      />

      <section className="content-section" aria-labelledby="revenue-readiness-title">
        <SectionHeader
          title="Kesiapan laporan"
          description="Definisi pembayaran, aturan finansial, dan sumber agregat harus tersedia sebelum laporan dapat disajikan."
          titleId="revenue-readiness-title"
        />
        <GatedFeatureNotice
          gateId="TD-14"
          title="Konfirmasi pelunasan Tunai belum ditetapkan"
          description="Pesanan berstatus COMPLETED tidak otomatis berarti pembayaran PAID. Halaman ini tidak menyatakan status lunas."
        />
        <GatedFeatureNotice
          gateId="TD-15"
          title="Formula pendapatan dan komisi belum ditetapkan"
          description="Aturan perhitungan, pembulatan, pengakuan, dan perlakuan pembatalan belum disahkan. Tidak ada nilai pendapatan atau komisi yang dihitung."
        />
        <GatedFeatureNotice
          gateId="TD-23"
          title="Definisi dan sumber laporan belum ditetapkan"
          description="KPI, sumber data, periode, timezone, dan strategi agregasi belum disahkan. Nilai transaksi yang bergantung pada formula tarif juga menunggu TD-11."
        />
        <EmptyState
          title="Laporan pendapatan belum tersedia"
          description="Mode DEMO tidak memakai transaksi atau pembayaran nyata maupun fixture finansial. Data yang belum tersedia bukan nilai nol."
        />
      </section>

      <section className="content-section" aria-labelledby="revenue-export-title">
        <SectionHeader
          title="Ketersediaan ekspor"
          description="Laporan finansial hanya dapat diunduh setelah seluruh syarat data, definisi, dan akses terpenuhi."
          titleId="revenue-export-title"
          actions={(
            <button
              type="button"
              className="btn btn-secondary"
              disabled
              aria-describedby="revenue-export-status"
            >
              Ekspor CSV
            </button>
          )}
        />
        <p id="revenue-export-status" className="page-subtitle">
          Ekspor belum tersedia: sumber finansial dan data sah tidak tersedia di DEMO. Gate TD-11/14/15 masih menahan formula tarif, bukti pelunasan, serta formula pendapatan dan komisi; TD-23 belum menetapkan KPI, periode, timezone, dan agregasi. Permission TD-10/29, autentikasi dan provisioning TD-09/26, serta cakupan field yang diizinkan juga belum terpenuhi.
        </p>
      </section>

      <p className="demo-footnote">
        Navigasi pratinjau: <Link to="/dashboard">kembali ke Dashboard Manajer</Link>.
      </p>
    </>
  );
}
