import { StatusBadge } from '../components/StatusBadge';

function BackendFeaturePage({ screen, title, description, endpoint, gateId }) {
  return (
    <>
      <header className="page-header">
        <div>
          <div className="screen-label">
            <StatusBadge label="Sumber backend" tone="info" prefix="[API]" />
            <span>{screen.matrixAlias} · {screen.stitchId} · {screen.row}/17</span>
          </div>
          <h1 className="page-title" tabIndex={-1}>{title}</h1>
          <p className="page-subtitle">{description}</p>
        </div>
      </header>
      <section className="state-card state-gated" role="status">
        <StatusBadge label={`Belum dibuka · ${gateId}`} tone="warning" prefix="[Gate]" />
        <h2>Data belum disediakan backend</h2>
        <p>{endpoint ? `Endpoint baca belum tersedia: ${endpoint}.` : 'Backend belum menyediakan endpoint baca untuk fitur ini.'}</p>
        <p>Halaman ini tidak menampilkan contoh yang menyerupai data operasional.</p>
      </section>
    </>
  );
}

export function AdminServicesPricingPage({ screen }) {
  return <BackendFeaturePage screen={screen} title="Layanan & Tarif" description="Informasi layanan dan tarif harus berasal dari backend." endpoint="GET /api/v1/admin/services dan /admin/pricing" gateId="TD-11 / TD-29" />;
}

export function AdminComplaintsPage({ screen }) {
  return <BackendFeaturePage screen={screen} title="Antrean Keluhan" description="Keluhan operasional hanya ditampilkan setelah endpoint backend tersedia." endpoint="GET /api/v1/admin/complaints" gateId="TD-21 / TD-29" />;
}

export function AdminMerchantsPage({ screen }) {
  return <BackendFeaturePage screen={screen} title="Manajemen Merchant" description="Data merchant dibaca dari layanan backend setelah cakupan disetujui." endpoint="GET /api/v1/admin/merchants" gateId="TD-29" />;
}

export function AdminMenusPage({ screen }) {
  return <BackendFeaturePage screen={screen} title="Manajemen Menu Makanan" description="Menu harus bersumber dari data backend yang aktif." endpoint="GET /api/v1/admin/menus" gateId="TD-29" />;
}

export function AdminPromotionsPage({ screen }) {
  return <BackendFeaturePage screen={screen} title="Pengelolaan Promo" description="Informasi dan status promo menunggu endpoint backend yang disetujui." endpoint="GET /api/v1/admin/promotions" gateId="TD-29" />;
}
