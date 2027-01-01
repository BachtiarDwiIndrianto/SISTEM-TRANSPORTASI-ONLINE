import { useEffect, useState } from 'react';
import { useLocation } from 'react-router-dom';
import { api, ApiError } from '../api/client';
import { DataTable } from './DataTable';
import { StatusBadge } from './StatusBadge';

const today = new Date().toISOString().slice(0, 10);
const twentyDaysAgo = new Date(Date.now() - 20 * 86400000).toISOString().slice(0, 10);
const BI_SAMPLE_URL = `/manager/reports/transactions?from=${twentyDaysAgo}T00:00:00Z&to=${today}T23:59:59Z&groupBy=day&limit=5`;

const ENDPOINTS = {
  '/dashboard': '/manager/dashboard',
  '/bi/performance': BI_SAMPLE_URL,
  '/bi/warehouse': '/manager/warehouse/overview',
  '/driver-analytics': '/manager/reports/driver-performance',
  '/customer-analytics': '/manager/reports/customer-performance',
  '/revenue-report': '/manager/reports/company',
  '/company-report': '/manager/reports/company',
  '/support-events': '/manager/support-events',
  '/notifications': '/notifications?limit=25',
  '/profile': 'session',
};

function endpointFor(pathname) {
  return ENDPOINTS[pathname] ?? null;
}

function renderRows(rows) {
  const safeRows = rows.slice(0, 8).map((row) => Object.fromEntries(Object.entries(row).slice(0, 4).map(([key, value]) => {
    return [key, value !== null && typeof value === 'object' ? JSON.stringify(value) : String(value ?? '-')];
  })));
  if (safeRows.length === 0) return <p>Backend merespons, tetapi belum ada data untuk filter ini.</p>;
  const columns = Object.keys(safeRows[0]).map((key) => ({ key, label: key }));
  return <DataTable caption="Respons data backend Manager" columns={columns} rows={safeRows} emptyMessage="Tidak ada data." />;
}

export function BackendConnectionStatus() {
  const { pathname } = useLocation();
  const endpoint = endpointFor(pathname);
  const [state, setState] = useState({ status: 'loading', endpoint });

  useEffect(() => {
    let current = true;
    if (endpoint === 'session' || !endpoint) {
      return () => { current = false; };
    }
    const timer = window.setTimeout(() => {
      api.get(endpoint).then(
        (payload) => { if (current) setState({ status: 'connected', endpoint, data: payload?.data }); },
        (error) => {
          if (!current) return;
          setState({
            status: error instanceof ApiError && error.isGated ? 'gated' : 'error',
            endpoint,
            message: error.message,
          });
        }
      );
    }, 0);
    return () => { current = false; window.clearTimeout(timer); };
  }, [endpoint]);

  const resolved = state.endpoint === endpoint ? state : { status: 'loading', endpoint };
  const display = endpoint === 'session'
    ? { status: 'session', message: 'Identitas akun dimuat dari sesi autentikasi backend.' }
    : !endpoint
      ? { status: 'unavailable', message: 'Endpoint baca khusus untuk fitur ini belum tersedia di backend.' }
      : resolved;

  const labels = {
    loading: ['Menghubungkan ke backend...', 'info'],
    connected: ['Backend merespons', 'success'],
    gated: ['Backend terhubung - fitur mengikuti gate', 'warning'],
    error: ['Backend tidak dapat memuat data', 'error'],
    unavailable: ['Endpoint belum tersedia', 'warning'],
    session: ['Sesi backend aktif', 'success'],
  };
  const [label, tone] = labels[display.status] ?? labels.error;
  const connectedRows = Array.isArray(display.data) ? display.data : display.data && typeof display.data === 'object' ? [display.data] : [];

  return (
    <section className="card" aria-label="Status koneksi backend">
      <div style={{ display: 'flex', gap: '0.75rem', alignItems: 'center', marginBottom: '0.75rem', flexWrap: 'wrap' }}>
        <StatusBadge label={label} tone={tone} />
        {endpoint && endpoint !== 'session' ? <code>{endpoint}</code> : null}
      </div>
      {display.status === 'connected' ? renderRows(connectedRows) : <p>{display.message || 'Memuat respons backend...'}</p>}
    </section>
  );
}
