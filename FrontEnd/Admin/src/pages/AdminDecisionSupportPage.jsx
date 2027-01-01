import { useCallback, useEffect, useMemo, useState } from 'react';
import { Link } from 'react-router-dom';
import { api } from '../api/client';
import { DataTable } from '../components/DataTable';
import { StatusBadge } from '../components/StatusBadge';

const TOP_RANK_BADGE = {
  1: { label: 'Peringkat 1', tone: 'success', prefix: '#1' },
  2: { label: 'Peringkat 2', tone: 'info', prefix: '#2' },
  3: { label: 'Peringkat 3', tone: 'warning', prefix: '#3' },
};

function renderRankCell(rank) {
  const badge = TOP_RANK_BADGE[Number(rank)];
  if (!badge) return rank;
  return <StatusBadge label={badge.label} tone={badge.tone} prefix={badge.prefix} />;
}

const ROLE_COPY = {
  driver: {
    label: 'Driver',
    title: 'Peringkat Driver',
    description: 'Penilaian kinerja Driver dari pesanan pada periode yang dipilih.',
  },
  customer: {
    label: 'Pelanggan',
    title: 'Peringkat Pelanggan',
    description: 'Penilaian aktivitas dan transaksi Pelanggan pada periode yang dipilih.',
  },
};

function dateOnly(date) {
  return date.toISOString().slice(0, 10);
}

function requestPeriod(from, to) {
  const start = new Date(`${from}T00:00:00+07:00`);
  const end = new Date(`${to}T00:00:00+07:00`);
  end.setUTCDate(end.getUTCDate() + 1);
  return `from=${encodeURIComponent(start.toISOString())}&to=${encodeURIComponent(end.toISOString())}`;
}

function displayValue(value, criterion, row) {
  if (value == null) return 'Belum tersedia';
  if (criterion.key === 'paidAmount') {
    return new Intl.NumberFormat('id-ID', { style: 'currency', currency: 'IDR', maximumFractionDigits: 0 }).format(value);
  }
  if (criterion.unit === '%') return `${Number(value).toFixed(1)}%`;
  if (criterion.unit === 'bintang') {
    const label = `${Number(value).toFixed(2)} / 5`;
    return row?.sample?.ratingSource === 'simulation' ? `${label} (simulasi)` : label;
  }
  return `${new Intl.NumberFormat('id-ID', { maximumFractionDigits: 2 }).format(value)} ${criterion.unit}`;
}

function PageHeader({ screen, title, description }) {
  return (
    <header className="page-header">
      <div>
        <div className="screen-label"><span>{screen.matrixAlias} · Admin · SPK</span></div>
        <h1 className="page-title" tabIndex={-1}>{title}</h1>
        <p className="page-subtitle">{description}</p>
      </div>
    </header>
  );
}

export function AdminDecisionSupportPage({ screen, mode = 'saw' }) {
  const isRawMode = mode === 'raw';
  const [role, setRole] = useState('driver');
  const [showSawResult, setShowSawResult] = useState(false);
  const [from, setFrom] = useState(() => {
    const date = new Date();
    date.setDate(date.getDate() - 29);
    return dateOnly(date);
  });
  const [to, setTo] = useState(() => dateOnly(new Date()));
  const [period, setPeriod] = useState(() => {
    const end = new Date();
    const start = new Date();
    start.setDate(start.getDate() - 29);
    return [dateOnly(start), dateOnly(end)];
  });
  const [requestState, setRequestState] = useState({ key: '', loading: true, error: '', result: null });
  const [validationError, setValidationError] = useState('');
  const [revision, setRevision] = useState(0);
  const reload = useCallback(() => setRevision((value) => value + 1), []);
  const path = useMemo(() => `/admin/decision-support?role=${role}&${requestPeriod(period[0], period[1])}`, [role, period]);
  const requestKey = `${path}:${revision}`;
  const loading = requestState.key !== requestKey || requestState.loading;
  const error = requestState.key === requestKey ? requestState.error : validationError;
  const result = requestState.key === requestKey ? requestState.result : null;

  useEffect(() => {
    let active = true;
    api.get(path)
      .then((response) => {
        if (active) setRequestState({ key: requestKey, loading: false, error: '', result: response?.data ?? null });
      })
      .catch((requestError) => {
        if (active) setRequestState({ key: requestKey, loading: false, error: requestError?.message || 'Data SPK tidak dapat dimuat.', result: null });
      });
    return () => { active = false; };
  }, [path, requestKey]);

  const copy = ROLE_COPY[role];
  const criteria = result?.criteria ?? [];
  const alternatives = result?.alternatives ?? [];
  const rankings = result?.rankings ?? [];
  const dataColumns = [
    { key: 'name', label: role === 'driver' ? 'Driver' : 'Pelanggan', render: (row) => <><strong>{row.name}</strong><br /><span>{row.publicId || `ID ${row.id}`}</span></> },
    ...criteria.map((criterion) => ({
      key: criterion.key,
      label: criterion.label,
      numeric: true,
      render: (row) => displayValue(row.values?.[criterion.key], criterion, row),
    })),
  ];
  const normalizationColumns = [
    { key: 'name', label: role === 'driver' ? 'Driver' : 'Pelanggan' },
    ...criteria.map((criterion) => ({
      key: criterion.key,
      label: criterion.label,
      numeric: true,
      render: (row) => row.normalizedValues?.[criterion.key] == null ? '—' : Number(row.normalizedValues[criterion.key]).toFixed(4),
    })),
  ];
  const rankingColumns = [
    { key: 'rank', label: 'Peringkat', numeric: true, render: (row) => renderRankCell(row.rank) },
    { key: 'name', label: role === 'driver' ? 'Driver' : 'Pelanggan' },
    ...criteria.map((criterion) => ({
      key: `w_${criterion.key}`,
      label: `W×R ${criterion.label}`,
      numeric: true,
      render: (row) => row.weightedValues?.[criterion.key] == null ? '—' : Number(row.weightedValues[criterion.key]).toFixed(4),
    })),
    { key: 'score', label: 'Nilai preferensi (V)', numeric: true, render: (row) => Number(row.score).toFixed(4) },
  ];

  function applyPeriod(event) {
    event.preventDefault();
    if (from > to) {
      setValidationError('Tanggal awal harus sama atau sebelum tanggal akhir.');
      return;
    }
    setValidationError('');
    setShowSawResult(false);
    setPeriod([from, to]);
  }

  return (
    <>
      <PageHeader
        screen={screen}
        title={isRawMode ? 'Data Kandidat Pra-SAW' : 'SPK Peringkat Pengguna'}
        description={
          isRawMode
            ? 'Data mentah kriteria Driver dan Pelanggan dari database sebelum dihitung dengan metode SAW.'
            : 'SAW memberi nilai preferensi Driver dan Pelanggan secara terpisah memakai lima kriteria berbobot.'
        }
      />

      <div className="page-actions" role="group" aria-label="Jenis peringkat">
        {Object.entries(ROLE_COPY).map(([key, item]) => (
          <button
            key={key}
            type="button"
            className={role === key ? 'btn btn-primary' : 'btn btn-secondary'}
            aria-pressed={role === key}
            onClick={() => { setRole(key); setShowSawResult(false); }}
          >
            {item.label}
          </button>
        ))}
        {isRawMode ? (
          <Link className="btn btn-secondary" to="/decision-support">Lihat Hasil Peringkat SAW</Link>
        ) : (
          <Link className="btn btn-secondary" to="/pre-saw-data">Lihat Data Pra-SAW</Link>
        )}
      </div>

      <p className="page-subtitle">{copy.description}</p>
      <h2>{isRawMode ? `Data Mentah ${copy.label}` : copy.title}</h2>

      <form className="card monitoring-select-filters" onSubmit={applyPeriod}>
        <label className="field-group">
          <span className="field-label">Dari tanggal</span>
          <input className="field-input" type="date" value={from} onChange={(event) => setFrom(event.target.value)} required />
        </label>
        <label className="field-group">
          <span className="field-label">Sampai tanggal</span>
          <input className="field-input" type="date" value={to} onChange={(event) => setTo(event.target.value)} required />
        </label>
        <button className="btn btn-primary" type="submit" disabled={loading}>Terapkan periode</button>
        <button className="btn btn-secondary" type="button" onClick={reload} disabled={loading}>Muat ulang</button>
      </form>

      {error ? <section className="state-card state-error" role="alert"><h2>SPK tidak dapat dimuat</h2><p>{error}</p><button type="button" className="btn btn-primary" onClick={reload}>Coba lagi</button></section> : null}
      {loading ? <section className="state-card" role="status"><h2>Menghitung data {copy.label}</h2><p>Data pesanan dan pembayaran dimuat dari backend.</p></section> : null}

      {!loading && !error && result ? (
        <>
          {!isRawMode ? (
            <>
              <section className="card">
                <h2>Lima kriteria dan bobot</h2>
                <p className="page-subtitle">Benefit makin tinggi makin baik. Cost makin rendah makin baik.</p>
                <DataTable
                  caption={`Kriteria SPK ${copy.label}`}
                  columns={[
                    { key: 'label', label: 'Kriteria' },
                    { key: 'type', label: 'Jenis', render: (row) => row.type === 'cost' ? 'Cost' : 'Benefit' },
                    { key: 'weight', label: 'Bobot', numeric: true, render: (row) => `${(row.weight * 100).toFixed(0)}%` },
                  ]}
                  rows={criteria}
                  emptyMessage="Kriteria belum tersedia."
                />
              </section>

              {!result.ready ? (
                <section className="state-card state-gated" role="status">
                  <h2>Peringkat belum dapat dihitung</h2>
                  <p>{result.note || 'Data belum memenuhi syarat perhitungan SAW.'}</p>
                  <p>Nilai yang tidak tersedia ditampilkan sebagai “Belum tersedia” dan tidak diganti dengan skor asumsi.</p>
                </section>
              ) : !showSawResult ? (
                <section className="card">
                  <h2>Perhitungan SAW</h2>
                  <p className="page-subtitle">
                    Periksa kriteria, bobot, dan data kandidat terlebih dahulu, lalu tekan tombol di bawah untuk menghitung peringkat SAW.
                  </p>
                  <div className="page-actions">
                    <button type="button" className="btn btn-primary" onClick={() => setShowSawResult(true)}>
                      Hitung Peringkat SAW
                    </button>
                  </div>
                </section>
              ) : (
                <>
                  <section className="card">
                    <h2>Matriks Normalisasi (R)</h2>
                    <p className="page-subtitle">Benefit: nilai / nilai maksimum. Cost: nilai minimum / nilai.</p>
                    <DataTable caption={`Normalisasi ${copy.label}`} columns={normalizationColumns} rows={rankings} emptyMessage="Belum ada data normalisasi." />
                  </section>
                  <section className="card">
                    <h2>Nilai Preferensi & Peringkat SAW (V)</h2>
                    {result.note ? <p className="page-subtitle" role="status">{result.note}</p> : null}
                    <DataTable caption={`Peringkat ${copy.label}`} columns={rankingColumns} rows={rankings} emptyMessage="Belum ada peringkat." />
                  </section>
                </>
              )}
            </>
          ) : null}

          <section className="card">
            <h2>{isRawMode ? `Data kandidat ${copy.label} (belum di-SAW)` : 'Data kandidat pada periode ini'}</h2>
            {isRawMode ? (
              <p className="page-subtitle">
                Menampilkan nilai mentah setiap kriteria langsung dari pesanan, pembayaran, riwayat status, dan rating sebelum normalisasi SAW.
              </p>
            ) : null}
            <DataTable caption={`Data kriteria ${copy.label}`} columns={dataColumns} rows={alternatives} emptyMessage="Tidak ada kandidat dengan pesanan pada periode ini." />
          </section>

          <p className="page-subtitle">Peringkat hanya untuk bahan evaluasi Admin, tidak mengubah status akun atau pembagian pesanan.</p>
        </>
      ) : null}
    </>
  );
}

export function AdminPreSawDataPage({ screen }) {
  return <AdminDecisionSupportPage screen={screen} mode="raw" />;
}
