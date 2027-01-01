import { Breadcrumbs, PageHeader } from '../components/PagePrimitives';
import { GatedFeatureNotice } from '../components/StateViews';

export function ManagerFoundationPage({ screen }) {
  return (
    <>
      <Breadcrumbs items={[{ label: screen.title }]} />
      <PageHeader
        eyebrow={`${screen.code} · Read-only`}
        title={screen.title}
        description="Halaman ini menampilkan informasi yang berasal dari backend."
      />
      <GatedFeatureNotice
        gateId={screen.path === '/notifications' ? 'TD-18 / TD-16' : screen.gateStatus}
        title="Data belum tersedia dari backend"
        description="Belum ada respons data yang dapat ditampilkan untuk halaman ini. Tidak ada data contoh yang digunakan."
      />
    </>
  );
}
