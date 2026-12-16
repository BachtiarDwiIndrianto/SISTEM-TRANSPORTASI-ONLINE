import { useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import { DataTable } from '../components/DataTable';
import { FilterToolbar } from '../components/FilterToolbar';
import { ModalDialog } from '../components/ModalDialog';
import {
  DemoSuccessState,
  EmptyState,
  ErrorBanner,
  ForbiddenState,
  GatedNotice,
  LoadingSkeleton,
  NoResultsState,
  OfflineStaleState,
} from '../components/StateViews';
import { StatusBadge } from '../components/StatusBadge';
import { ADMIN_ROUTES } from '../routes/adminRoutes';

const DEMO_STATES = [
  ['success', 'DEMO · Sukses lokal'],
  ['loading', 'DEMO · Memuat'],
  ['empty', 'DEMO · Kosong'],
  ['no-results', 'DEMO · Tanpa hasil'],
  ['error', 'DEMO · Error'],
  ['offline', 'DEMO · Offline/stale'],
  ['forbidden', 'DEMO · Forbidden'],
  ['gated', 'DEMO · Gate'],
];

export function AdminFoundationPage({ screen }) {
  const params = useParams();
  const [viewMode, setViewMode] = useState('success');
  const [search, setSearch] = useState('');
  const [isModalOpen, setIsModalOpen] = useState(false);

  const paramEntries = Object.entries(params);
  const filteredRoutes = ADMIN_ROUTES.filter((item) =>
    `${item.matrixAlias} ${item.stitchId || ''} ${item.title} ${item.path}`
      .toLowerCase()
      .includes(search.trim().toLowerCase())
  );

  function showSuccess() {
    setViewMode('success');
  }

  return (
    <>
      <div className="page-header">
        <div>
          <div className="demo-screen-label">
            <StatusBadge label="Mode lokal" tone="warning" prefix="[DEMO]" />
            <span>
              {screen.matrixAlias}
              {screen.stitchId ? ` · ${screen.stitchId}` : ' · ID Stitch tidak dicantumkan'}
              {' '}({screen.row}/17)
            </span>
          </div>
          <h1 className="page-title" tabIndex={-1}>{screen.title}</h1>
          <p className="page-subtitle tabular-nums">
            Route: {screen.path}
            {paramEntries.length > 0
              ? ` | Parameter DEMO: ${paramEntries.map(([key, value]) => `${key}=${value}`).join(', ')}`
              : ''}
          </p>
        </div>

        <div className="page-actions">
          <button
            type="button"
            className="btn btn-secondary"
            onClick={() => setIsModalOpen(true)}
          >
            Info DEMO & Gate
          </button>
          <Link to="/dashboard" className="btn btn-ghost">
            Kembali ke Dashboard DEMO
          </Link>
        </div>
      </div>

      <GatedNotice
        gateId={`${screen.matrixAlias} · DEMO`}
        title="Aksi operasional dinonaktifkan"
        description="Halaman ini hanya kerangka route dengan metadata lokal. Tidak ada perubahan data atau authorization yang dijalankan."
      />

      <section className="demo-state-picker" role="group" aria-label="Simulasi delapan state DEMO lokal">
        {DEMO_STATES.map(([key, label]) => (
          <button
            key={key}
            type="button"
            className={`btn-chip ${viewMode === key ? 'is-selected' : ''}`}
            aria-pressed={viewMode === key}
            onClick={() => setViewMode(key)}
          >
            {label}
          </button>
        ))}
      </section>

      {viewMode === 'success' ? <DemoSuccessState /> : null}

      {viewMode === 'loading' ? (
        <LoadingSkeleton message={`DEMO · Simulasi loading lokal untuk ${screen.title}. Tidak ada request jaringan.`} />
      ) : null}

      {viewMode === 'empty' ? (
        <EmptyState
          title="DEMO · Tidak ada fixture operasional"
          description="State kosong berarti sumber data tidak memiliki record. Fixture Phase 5C hanya metadata screen dan tidak berisi data pelanggan, driver, order, atau transaksi."
          actionLabel="DEMO · Kembali ke sukses lokal"
          onAction={showSuccess}
        />
      ) : null}

      {viewMode === 'no-results' ? (
        <NoResultsState
          query={search}
          onReset={() => {
            setSearch('');
            showSuccess();
          }}
        />
      ) : null}

      {viewMode === 'error' ? (
        <ErrorBanner
          title="Simulasi error lokal"
          message="DEMO · Hanya state antarmuka. Tidak ada kegagalan server atau request jaringan."
          onRetry={showSuccess}
        />
      ) : null}

      {viewMode === 'offline' ? <OfflineStaleState onRetry={showSuccess} /> : null}
      {viewMode === 'forbidden' ? <ForbiddenState /> : null}

      {viewMode === 'gated' ? (
        <GatedNotice
          gateId="DEMO · simulasi state"
          title="DEMO · Fitur masih dikunci"
          description="Ini state gate visual. Status gate mengikuti keputusan proyek; simulasi ini tidak memberi atau memeriksa permission."
        />
      ) : null}

      {viewMode === 'success' ? (
        <section className="inventory-section" aria-label="Inventaris route DEMO">
          <FilterToolbar
            searchId={`filter-${screen.matrixAlias}`}
            searchLabel="DEMO · Saring inventaris route"
            searchValue={search}
            onSearchChange={setSearch}
            onReset={() => setSearch('')}
            placeholder="Cari alias, ID Stitch, atau nama screen..."
          />

          {filteredRoutes.length === 0 ? (
            <NoResultsState query={search} onReset={() => setSearch('')} />
          ) : (
            <DataTable
              caption={`Inventaris route DEMO untuk ${screen.title}`}
              columns={[
                { key: 'matrixAlias', label: 'Alias Matrix' },
                { key: 'stitchId', label: 'ID Stitch literal', render: (item) => item.stitchId || 'Tidak dicantumkan' },
                { key: 'title', label: 'Nama Screen Resmi' },
                { key: 'path', label: 'Route' },
              ]}
              rows={filteredRoutes}
            />
          )}
        </section>
      ) : null}

      <ModalDialog
        isOpen={isModalOpen}
        title={`${screen.matrixAlias} · ${screen.title}`}
        onClose={() => setIsModalOpen(false)}
      >
        <p className="page-subtitle">
          DEMO · Metadata ini bukan permission. Semua aksi operasional tetap dinonaktifkan dan route tidak memeriksa authorization.
        </p>
      </ModalDialog>
    </>
  );
}
