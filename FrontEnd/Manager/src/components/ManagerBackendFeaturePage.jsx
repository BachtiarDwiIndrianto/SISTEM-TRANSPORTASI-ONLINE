import { Link } from 'react-router-dom';
import { Breadcrumbs, PageHeader } from './PagePrimitives';
import { GatedFeatureNotice, ReadOnlyNotice } from './StateViews';

export function ManagerBackendFeaturePage({ title, eyebrow, description, gateId, gateTitle, gateDescription }) {
  return (
    <>
      <Breadcrumbs items={[{ label: title }]} />
      <PageHeader eyebrow={eyebrow} title={title} description={description} />
      <ReadOnlyNotice title="Akses Manager hanya baca" description="Data dan aksi operasional tetap dikendalikan backend." />
      <section className="content-section">
        <GatedFeatureNotice gateId={gateId} title={gateTitle} description={gateDescription} />
      </section>
      <p className="page-subtitle"><Link to="/dashboard">Kembali ke Dashboard</Link></p>
    </>
  );
}
