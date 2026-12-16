import { useState } from 'react';
import { Link } from 'react-router-dom';
import { DataTable } from '../components/DataTable';
import { Breadcrumbs, FilterBar, PageHeader, SearchField } from '../components/PagePrimitives';
import {
  EmptyState,
  ErrorState,
  GatedFeatureNotice,
  LoadingState,
  ReadOnlyNotice,
} from '../components/StateViews';
import { MANAGER_ROUTES } from '../routes/managerRoutes';

export function ManagerFoundationPage({ screen }) {
  const [viewMode, setViewMode] = useState('ready');
  const [search, setSearch] = useState('');

  const filteredRoutes = MANAGER_ROUTES.filter((item) =>
    `${item.code} ${item.title} ${item.path}`
      .toLowerCase()
      .includes(search.trim().toLowerCase())
  );

  return (
    <>
      <Breadcrumbs items={[{ label: screen.title }]} />
      <PageHeader
        eyebrow={`${screen.code} · Screen ${screen.index} dari 10`}
        title={screen.title}
        description={`Route: ${screen.path} · Akses: read-only`}
        actions={<Link to="/dashboard" className="btn btn-ghost">Kembali ke Dashboard</Link>}
      />

      {screen.isGated ? (
        <GatedFeatureNotice
          gateId={screen.gateStatus}
          title="Metrik atau ekspor masih ditahan"
          description="Konten ini belum ditetapkan dan tidak memuat metrik atau data bisnis."
        />
      ) : null}

      <div className="demo-state-picker" role="group" aria-label="Pilih simulasi state UI DEMO">
        {[
          ['ready', 'Siap'],
          ['loading', 'Memuat'],
          ['empty', 'Kosong'],
          ['error', 'Error'],
        ].map(([key, label]) => (
          <button
            key={key}
            type="button"
            className={`btn-chip ${viewMode === key ? 'is-selected' : ''}`}
            aria-pressed={viewMode === key}
            onClick={() => setViewMode(key)}
          >
            DEMO · {label}
          </button>
        ))}
      </div>

      {viewMode === 'loading' ? (
        <LoadingState title="Simulasi loading DEMO" message={`Contoh kerangka UI untuk ${screen.title}. Tidak ada data yang dimuat.`} />
      ) : null}

      {viewMode === 'empty' ? (
        <EmptyState
          title="Belum ada data laporan"
          description="Screen ini masih berupa fondasi. Tidak ada fixture bisnis atau koneksi data pada mode DEMO."
          actionLabel="Kembali ke mode siap"
          onAction={() => setViewMode('ready')}
        />
      ) : null}

      {viewMode === 'error' ? (
        <ErrorState title="Simulasi error DEMO" message="Contoh tampilan error lokal. Tidak ada request yang dikirim." />
      ) : null}

      {viewMode === 'ready' ? (
        <>
          <ReadOnlyNotice
            title="Fondasi read-only"
            description="Halaman ini belum menyajikan analitik. Pencarian di bawah hanya menyaring registry lokal Manager."
          />

          <FilterBar onReset={() => setSearch('')} label="Pencarian registry lokal">
            <SearchField
              id={`filter-${screen.code}`}
              label="Cari registry screen"
              value={search}
              onChange={setSearch}
              placeholder="Cari kode atau nama screen..."
            />
          </FilterBar>

          <DataTable
            caption={`Tabel referensi untuk ${screen.title}`}
            columns={[
              { key: 'code', label: 'Kode' },
              { key: 'title', label: 'Nama Layar' },
              { key: 'path', label: 'Target Rute' },
              { key: 'gateStatus', label: 'Status Gate' },
            ]}
            rows={filteredRoutes}
            emptyMessage="Tidak ada rute yang cocok dengan kata kunci pencarian."
          />
        </>
      ) : null}
    </>
  );
}
