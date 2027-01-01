import { useId, useMemo, useState } from 'react';

const money = new Intl.NumberFormat('id-ID', {
  style: 'currency',
  currency: 'IDR',
  maximumFractionDigits: 0,
});
const compactMoney = new Intl.NumberFormat('id-ID', {
  notation: 'compact',
  maximumFractionDigits: 1,
});
const integer = new Intl.NumberFormat('id-ID');
const percentFmt = new Intl.NumberFormat('id-ID', {
  minimumFractionDigits: 1,
  maximumFractionDigits: 1,
});

const SERVICE_COLORS = {
  OJEK: '#087E72',
  MOBIL: '#C4692F',
  FOOD: '#3D6B8A',
  DELIVERY: '#B04C54',
};

const SERVICE_LABELS = {
  OJEK: 'Ojek',
  MOBIL: 'Mobil',
  FOOD: 'Makanan',
  DELIVERY: 'Kirim Barang',
};

const TREND_METRICS = [
  {
    key: 'total',
    label: 'Pesanan',
    title: 'Tren Pesanan per Periode',
    description: 'Jumlah seluruh order pada analytics.fact_order_daily, mencakup semua status.',
    format: (v) => integer.format(v),
    axisFormat: (v) => integer.format(v),
  },
  {
    key: 'completedPaidOrders',
    label: 'Selesai & Lunas',
    title: 'Tren Order Selesai & Lunas',
    description: 'Order dengan status selesai dan pembayaran terkonfirmasi.',
    format: (v) => integer.format(v),
    axisFormat: (v) => integer.format(v),
  },
  {
    key: 'companyCommission',
    label: 'Komisi (15%)',
    title: 'Tren Komisi Perusahaan (Simulasi)',
    description: 'Simulasi 15% dari ongkir eligible pada order selesai dan lunas.',
    format: (v) => money.format(v),
    axisFormat: (v) => `Rp${compactMoney.format(v)}`,
  },
  {
    key: 'driverGrossEarnings',
    label: 'Pendapatan Driver (85%)',
    title: 'Tren Pendapatan Kotor Driver (Simulasi)',
    description: 'Simulasi 85% dari ongkir eligible pada order selesai dan lunas.',
    format: (v) => money.format(v),
    axisFormat: (v) => `Rp${compactMoney.format(v)}`,
  },
];

function formatPeriodShort(value) {
  if (!value) return '-';
  const d = new Date(value);
  if (Number.isNaN(d.getTime())) return String(value);
  return new Intl.DateTimeFormat('id-ID', { day: '2-digit', month: 'short' }).format(d);
}

function formatPeriodFull(value) {
  if (!value) return 'Tidak tersedia';
  const d = new Date(value);
  if (Number.isNaN(d.getTime())) return String(value);
  return new Intl.DateTimeFormat('id-ID', { dateStyle: 'medium' }).format(d);
}

function buildSmoothPath(points) {
  if (points.length === 0) return '';
  if (points.length === 1) return `M ${points[0].x} ${points[0].y}`;
  let d = `M ${points[0].x} ${points[0].y}`;
  for (let i = 0; i < points.length - 1; i += 1) {
    const p0 = points[i];
    const p1 = points[i + 1];
    const cx = (p0.x + p1.x) / 2;
    d += ` C ${cx} ${p0.y}, ${cx} ${p1.y}, ${p1.x} ${p1.y}`;
  }
  return d;
}

export function BiHeroTrendChart({ rows }) {
  const gradId = useId().replace(/:/g, '');
  const [metricKey, setMetricKey] = useState('total');
  const [viewMode, setViewMode] = useState('services'); // 'services' | 'total'
  const [activeIndex, setActiveIndex] = useState(null);

  const metric = TREND_METRICS.find((m) => m.key === metricKey) ?? TREND_METRICS[0];

  const { dates, services, grouped, totalsByDate } = useMemo(() => {
    const map = new Map();
    const svcSet = new Set();
    for (const row of rows) {
      const dateKey = new Date(row.period).toISOString().slice(0, 10);
      if (!map.has(dateKey)) map.set(dateKey, new Map());
      const val = Number(row[metric.key] ?? 0);
      map.get(dateKey).set(row.serviceCode, (map.get(dateKey).get(row.serviceCode) ?? 0) + val);
      if (row.serviceCode) svcSet.add(row.serviceCode);
    }
    const sortedDates = [...map.keys()].sort();
    const sortedServices = [...svcSet].sort();
    const totals = sortedDates.map((d) => {
      let sum = 0;
      for (const s of sortedServices) sum += map.get(d).get(s) ?? 0;
      return sum;
    });
    return { dates: sortedDates, services: sortedServices, grouped: map, totalsByDate: totals };
  }, [rows, metric.key]);

  if (!dates.length) {
    return (
      <article className="bi-hero-card">
        <div className="bi-card-head">
          <div>
            <h2>{metric.title}</h2>
            <p>{metric.description}</p>
          </div>
        </div>
        <p className="bi-empty-note">Belum ada data warehouse untuk rentang tanggal ini.</p>
      </article>
    );
  }

  const maxValue =
    viewMode === 'total'
      ? Math.max(1, ...totalsByDate)
      : Math.max(1, ...rows.map((r) => Number(r[metric.key] ?? 0)));

  const chart = { left: 74, top: 20, width: 790, height: 210 };
  const x = (idx) =>
    chart.left + (dates.length < 2 ? chart.width / 2 : (idx * chart.width) / (dates.length - 1));
  const y = (val) => chart.top + chart.height - (val / maxValue) * chart.height;
  const baselineY = chart.top + chart.height;

  const tickIndices =
    dates.length <= 6
      ? dates.map((_, i) => i)
      : [...new Set([0, Math.floor((dates.length - 1) * 0.25), Math.floor((dates.length - 1) * 0.5), Math.floor((dates.length - 1) * 0.75), dates.length - 1])];

  const inspectedIndex = activeIndex !== null && activeIndex < dates.length ? activeIndex : dates.length - 1;
  const inspectedDate = dates[inspectedIndex];

  const totalPoints = dates.map((d, i) => ({ x: x(i), y: y(totalsByDate[i]), value: totalsByDate[i], date: d }));
  const totalPath = buildSmoothPath(totalPoints);
  const totalAreaPath = totalPoints.length
    ? `${totalPath} L ${totalPoints[totalPoints.length - 1].x} ${baselineY} L ${totalPoints[0].x} ${baselineY} Z`
    : '';

  return (
    <article className="bi-hero-card">
      <div className="bi-card-head bi-hero-head">
        <div>
          <h2>{metric.title}</h2>
          <p>{metric.description}</p>
        </div>
        <div className="bi-controls-cluster">
          <div className="bi-segmented" role="group" aria-label="Pilih metrik tren">
            {TREND_METRICS.map((item) => (
              <button
                key={item.key}
                type="button"
                className={item.key === metricKey ? 'bi-seg-btn is-active' : 'bi-seg-btn'}
                aria-pressed={item.key === metricKey}
                onClick={() => setMetricKey(item.key)}
              >
                {item.label}
              </button>
            ))}
          </div>
          <div className="bi-segmented" role="group" aria-label="Mode tampilan garis">
            <button
              type="button"
              className={viewMode === 'services' ? 'bi-seg-btn is-active' : 'bi-seg-btn'}
              aria-pressed={viewMode === 'services'}
              onClick={() => setViewMode('services')}
            >
              Per Layanan
            </button>
            <button
              type="button"
              className={viewMode === 'total' ? 'bi-seg-btn is-active' : 'bi-seg-btn'}
              aria-pressed={viewMode === 'total'}
              onClick={() => setViewMode('total')}
            >
              Total Area
            </button>
          </div>
        </div>
      </div>

      <div className="bi-inspect-strip" aria-live="polite">
        <span className="bi-inspect-date">{formatPeriodFull(inspectedDate)}</span>
        <div className="bi-inspect-values">
          {viewMode === 'total' ? (
            <span className="bi-inspect-chip">
              <i style={{ backgroundColor: '#162b4d' }} aria-hidden="true" />
              Total: <strong>{metric.format(totalsByDate[inspectedIndex] ?? 0)}</strong>
            </span>
          ) : (
            services.map((svc) => (
              <span className="bi-inspect-chip" key={svc}>
                <i style={{ backgroundColor: SERVICE_COLORS[svc] ?? '#59636E' }} aria-hidden="true" />
                {SERVICE_LABELS[svc] ?? svc}:{' '}
                <strong>{metric.format(grouped.get(inspectedDate)?.get(svc) ?? 0)}</strong>
              </span>
            ))
          )}
        </div>
      </div>

      <svg
        className="bi-hero-svg"
        viewBox="0 0 888 265"
        role="img"
        aria-label={`${metric.title}, ${dates.length} periode, maksimum ${metric.format(maxValue)}`}
        onMouseLeave={() => setActiveIndex(null)}
      >
        <defs>
          <linearGradient id={`${gradId}-total`} x1="0" y1="0" x2="0" y2="1">
            <stop offset="0%" stopColor="#162b4d" stopOpacity="0.22" />
            <stop offset="100%" stopColor="#162b4d" stopOpacity="0.01" />
          </linearGradient>
          {services.map((svc) => (
            <linearGradient key={svc} id={`${gradId}-${svc}`} x1="0" y1="0" x2="0" y2="1">
              <stop offset="0%" stopColor={SERVICE_COLORS[svc] ?? '#59636E'} stopOpacity="0.14" />
              <stop offset="100%" stopColor={SERVICE_COLORS[svc] ?? '#59636E'} stopOpacity="0" />
            </linearGradient>
          ))}
        </defs>

        {[0, 0.25, 0.5, 0.75, 1].map((fraction) => {
          const yy = chart.top + fraction * chart.height;
          return (
            <g key={fraction}>
              <line
                x1={chart.left}
                x2={chart.left + chart.width}
                y1={yy}
                y2={yy}
                className={fraction === 1 ? 'bi-chart-baseline' : 'bi-chart-gridline'}
              />
              <text x={chart.left - 10} y={yy + 4} textAnchor="end" className="bi-chart-axis-label">
                {metric.axisFormat(Math.round(maxValue * (1 - fraction)))}
              </text>
            </g>
          );
        })}

        <line
          x1={x(inspectedIndex)}
          x2={x(inspectedIndex)}
          y1={chart.top}
          y2={baselineY}
          className="bi-chart-crosshair"
        />

        {viewMode === 'total' ? (
          <g>
            <path d={totalAreaPath} fill={`url(#${gradId}-total)`} />
            <path d={totalPath} fill="none" stroke="#162b4d" strokeWidth="3" strokeLinecap="round" />
            {totalPoints.map((pt, idx) => (
              <circle
                key={pt.date}
                cx={pt.x}
                cy={pt.y}
                r={idx === inspectedIndex ? 5.5 : 3.5}
                fill={idx === inspectedIndex ? '#b45309' : '#162b4d'}
                stroke="#ffffff"
                strokeWidth="1.5"
              >
                <title>{`${formatPeriodFull(pt.date)}: ${metric.format(pt.value)}`}</title>
              </circle>
            ))}
          </g>
        ) : (
          services.map((svc) => {
            const color = SERVICE_COLORS[svc] ?? '#59636E';
            const pts = dates.map((d, idx) => {
              const val = grouped.get(d).get(svc) ?? 0;
              return { x: x(idx), y: y(val), value: val, date: d };
            });
            const linePath = buildSmoothPath(pts);
            const areaPath = pts.length
              ? `${linePath} L ${pts[pts.length - 1].x} ${baselineY} L ${pts[0].x} ${baselineY} Z`
              : '';
            return (
              <g key={svc}>
                <path d={areaPath} fill={`url(#${gradId}-${svc})`} />
                <path d={linePath} fill="none" stroke={color} strokeWidth="2.5" strokeLinecap="round" />
                {pts.map((pt, idx) => (
                  <circle
                    key={pt.date}
                    cx={pt.x}
                    cy={pt.y}
                    r={idx === inspectedIndex ? 5 : 3}
                    fill={color}
                    stroke="#ffffff"
                    strokeWidth="1.25"
                  >
                    <title>{`${formatPeriodFull(pt.date)} - ${SERVICE_LABELS[svc] ?? svc}: ${metric.format(pt.value)}`}</title>
                  </circle>
                ))}
              </g>
            );
          })
        )}

        {dates.map((d, idx) => {
          const bandWidth = dates.length < 2 ? chart.width : chart.width / (dates.length - 1);
          return (
            <rect
              key={d}
              x={x(idx) - bandWidth / 2}
              y={chart.top}
              width={bandWidth}
              height={chart.height}
              fill="transparent"
              style={{ cursor: 'pointer' }}
              onMouseEnter={() => setActiveIndex(idx)}
              onClick={() => setActiveIndex(idx)}
            />
          );
        })}

        {tickIndices.map((idx) => (
          <text
            key={dates[idx]}
            x={x(idx)}
            y={baselineY + 22}
            textAnchor={idx === 0 ? 'start' : idx === dates.length - 1 ? 'end' : 'middle'}
            className="bi-chart-axis-label"
          >
            {formatPeriodShort(dates[idx])}
          </text>
        ))}
      </svg>

      {viewMode === 'services' ? (
        <div className="bi-chart-legend" aria-label="Legenda layanan">
          {services.map((svc) => (
            <span key={svc}>
              <i style={{ backgroundColor: SERVICE_COLORS[svc] ?? '#59636E' }} aria-hidden="true" />
              {SERVICE_LABELS[svc] ?? svc}
            </span>
          ))}
        </div>
      ) : null}
    </article>
  );
}

export function BiStackedBarChart({ rows }) {
  const [hoveredPeriod, setHoveredPeriod] = useState(null);
  const [focusService, setFocusService] = useState(null);

  const { dates, services, grouped, maxTotal } = useMemo(() => {
    const map = new Map();
    const svcSet = new Set();
    for (const row of rows) {
      const dateKey = new Date(row.period).toISOString().slice(0, 10);
      if (!map.has(dateKey)) map.set(dateKey, new Map());
      const val = Number(row.total ?? 0);
      map.get(dateKey).set(row.serviceCode, (map.get(dateKey).get(row.serviceCode) ?? 0) + val);
      if (row.serviceCode) svcSet.add(row.serviceCode);
    }
    const sortedDates = [...map.keys()].sort();
    const sortedServices = [...svcSet].sort();
    let maxVal = 1;
    for (const d of sortedDates) {
      let sum = 0;
      for (const s of sortedServices) sum += map.get(d).get(s) ?? 0;
      if (sum > maxVal) maxVal = sum;
    }
    return { dates: sortedDates, services: sortedServices, grouped: map, maxTotal: maxVal };
  }, [rows]);

  if (!dates.length) {
    return (
      <article className="bi-panel-card">
        <h2>Komposisi Layanan per Periode</h2>
        <p className="bi-card-desc">Distribusi volume pesanan bertumpuk untuk melihat pergeseran bauran layanan.</p>
        <p className="bi-empty-note">Belum ada data untuk ditampilkan.</p>
      </article>
    );
  }

  const chart = { left: 48, top: 18, width: 470, height: 186 };
  const slotWidth = chart.width / dates.length;
  const barWidth = Math.max(8, Math.min(28, slotWidth * 0.62));
  const baselineY = chart.top + chart.height;
  const activeDate = hoveredPeriod ?? dates[dates.length - 1];

  const activeTotal = services.reduce((sum, s) => sum + (grouped.get(activeDate)?.get(s) ?? 0), 0);

  return (
    <article className="bi-panel-card">
      <div className="bi-card-head">
        <div>
          <h2>Komposisi Layanan per Periode</h2>
          <p className="bi-card-desc">Volume pesanan bertumpuk per periode. Klik legenda untuk menyorot satu layanan.</p>
        </div>
        <div className="bi-pill-stat">
          <span>{formatPeriodShort(activeDate)}</span>
          <strong className="tabular-nums">{integer.format(activeTotal)} order</strong>
        </div>
      </div>

      <svg
        className="bi-panel-svg"
        viewBox="0 0 540 236"
        role="img"
        aria-label={`Grafik batang bertumpuk komposisi layanan untuk ${dates.length} periode`}
        onMouseLeave={() => setHoveredPeriod(null)}
      >
        {[0, 0.5, 1].map((fraction) => {
          const yy = chart.top + fraction * chart.height;
          return (
            <g key={fraction}>
              <line
                x1={chart.left}
                x2={chart.left + chart.width}
                y1={yy}
                y2={yy}
                className={fraction === 1 ? 'bi-chart-baseline' : 'bi-chart-gridline'}
              />
              <text x={chart.left - 8} y={yy + 4} textAnchor="end" className="bi-chart-axis-label">
                {integer.format(Math.round(maxTotal * (1 - fraction)))}
              </text>
            </g>
          );
        })}

        {dates.map((date, idx) => {
          const barX = chart.left + idx * slotWidth + (slotWidth - barWidth) / 2;
          let currentY = baselineY;
          const isHovered = date === activeDate;

          return (
            <g
              key={date}
              style={{ cursor: 'pointer' }}
              onMouseEnter={() => setHoveredPeriod(date)}
              onClick={() => setHoveredPeriod(date)}
            >
              {isHovered ? (
                <rect
                  x={chart.left + idx * slotWidth + 1}
                  y={chart.top}
                  width={Math.max(4, slotWidth - 2)}
                  height={chart.height}
                  rx="4"
                  fill="#162b4d"
                  fillOpacity="0.06"
                />
              ) : null}
              {services.map((svc) => {
                const val = grouped.get(date)?.get(svc) ?? 0;
                const segH = (val / maxTotal) * chart.height;
                if (segH <= 0) return null;
                currentY -= segH;
                const dimmed = focusService && focusService !== svc;
                return (
                  <rect
                    key={svc}
                    x={barX}
                    y={currentY}
                    width={barWidth}
                    height={Math.max(1.5, segH - 0.8)}
                    rx="2"
                    fill={SERVICE_COLORS[svc] ?? '#59636E'}
                    opacity={dimmed ? 0.22 : 1}
                  >
                    <title>{`${formatPeriodFull(date)} - ${SERVICE_LABELS[svc] ?? svc}: ${integer.format(val)} pesanan`}</title>
                  </rect>
                );
              })}
            </g>
          );
        })}

        {dates.map((date, idx) => {
          const showLabel =
            dates.length <= 7 || idx === 0 || idx === dates.length - 1 || idx === Math.floor(dates.length / 2);
          if (!showLabel) return null;
          return (
            <text
              key={date}
              x={chart.left + idx * slotWidth + slotWidth / 2}
              y={baselineY + 20}
              textAnchor={idx === 0 ? 'start' : idx === dates.length - 1 ? 'end' : 'middle'}
              className="bi-chart-axis-label"
            >
              {formatPeriodShort(date)}
            </text>
          );
        })}
      </svg>

      <div className="bi-legend-filter" role="group" aria-label="Sorot layanan pada grafik batang">
        {services.map((svc) => {
          const active = focusService === svc;
          return (
            <button
              key={svc}
              type="button"
              className={active ? 'bi-legend-chip is-selected' : 'bi-legend-chip'}
              aria-pressed={active}
              onClick={() => setFocusService(active ? null : svc)}
            >
              <i style={{ backgroundColor: SERVICE_COLORS[svc] ?? '#59636E' }} aria-hidden="true" />
              {SERVICE_LABELS[svc] ?? svc}
            </button>
          );
        })}
      </div>
    </article>
  );
}

export function BiServiceMixDonut({ rows }) {
  const [dimension, setDimension] = useState('total'); // 'total' | 'eligibleFare'
  const [hoveredSvc, setHoveredSvc] = useState(null);

  const { items, grandTotal } = useMemo(() => {
    const totals = new Map();
    for (const row of rows) {
      const code = row.serviceCode || 'LAINNYA';
      totals.set(code, (totals.get(code) ?? 0) + Number(row[dimension] ?? 0));
    }
    const sum = [...totals.values()].reduce((acc, v) => acc + v, 0);
    const list = [...totals.entries()]
      .map(([code, value]) => ({
        code,
        label: SERVICE_LABELS[code] ?? code,
        value,
        percent: sum > 0 ? (value / sum) * 100 : 0,
        color: SERVICE_COLORS[code] ?? '#59636E',
      }))
      .sort((a, b) => b.value - a.value);
    return { items: list, grandTotal: sum };
  }, [rows, dimension]);

  const radius = 58;
  const circumference = 2 * Math.PI * radius;
  const segments = useMemo(() => {
    return items.reduce((acc, item) => {
      const prevOffset = acc.length ? acc[acc.length - 1].offset + acc[acc.length - 1].len : 0;
      const len = grandTotal > 0 ? (item.value / grandTotal) * circumference : 0;
      acc.push({ ...item, len, offset: prevOffset });
      return acc;
    }, []);
  }, [items, grandTotal, circumference]);

  const activeSeg = segments.find((s) => s.code === hoveredSvc) ?? null;
  const formatVal = (v) => (dimension === 'eligibleFare' ? `Rp${compactMoney.format(v)}` : integer.format(v));
  const formatFull = (v) => (dimension === 'eligibleFare' ? money.format(v) : integer.format(v));

  return (
    <article className="bi-panel-card">
      <div className="bi-card-head">
        <div>
          <h2>Pangsa Layanan</h2>
          <p className="bi-card-desc">Kontribusi masing-masing layanan pada periode terpilih.</p>
        </div>
        <div className="bi-segmented" role="group" aria-label="Dimensi pangsa layanan">
          <button
            type="button"
            className={dimension === 'total' ? 'bi-seg-btn is-active' : 'bi-seg-btn'}
            aria-pressed={dimension === 'total'}
            onClick={() => setDimension('total')}
          >
            Pesanan
          </button>
          <button
            type="button"
            className={dimension === 'eligibleFare' ? 'bi-seg-btn is-active' : 'bi-seg-btn'}
            aria-pressed={dimension === 'eligibleFare'}
            onClick={() => setDimension('eligibleFare')}
          >
            Ongkir
          </button>
        </div>
      </div>

      {grandTotal === 0 ? (
        <p className="bi-empty-note">Belum ada transaksi untuk menghitung pangsa layanan.</p>
      ) : (
        <div className="bi-donut-wrap">
          <svg
            width="164"
            height="164"
            viewBox="0 0 164 164"
            className="bi-donut-svg"
            role="img"
            aria-label={`Diagram donat pangsa layanan, total ${formatFull(grandTotal)}`}
            onMouseLeave={() => setHoveredSvc(null)}
          >
            <circle cx="82" cy="82" r={radius} fill="none" stroke="#eeeae1" strokeWidth="22" />
            {segments.map((seg) => {
              const isActive = hoveredSvc === seg.code;
              return (
                <circle
                  key={seg.code}
                  cx="82"
                  cy="82"
                  r={radius}
                  fill="none"
                  stroke={seg.color}
                  strokeWidth={isActive ? 26 : 22}
                  strokeDasharray={`${Math.max(0, seg.len - 1.5)} ${circumference}`}
                  strokeDashoffset={-seg.offset}
                  transform="rotate(-90 82 82)"
                  style={{ cursor: 'pointer', transition: 'stroke-width 150ms ease, opacity 150ms ease' }}
                  opacity={hoveredSvc && !isActive ? 0.45 : 1}
                  onMouseEnter={() => setHoveredSvc(seg.code)}
                  onClick={() => setHoveredSvc(isActive ? null : seg.code)}
                >
                  <title>{`${seg.label}: ${formatFull(seg.value)} (${percentFmt.format(seg.percent)}%)`}</title>
                </circle>
              );
            })}
            <text x="82" y="77" textAnchor="middle" className="bi-donut-center-val">
              {activeSeg ? formatVal(activeSeg.value) : formatVal(grandTotal)}
            </text>
            <text x="82" y="96" textAnchor="middle" className="bi-donut-center-sub">
              {activeSeg ? `${activeSeg.label} (${percentFmt.format(activeSeg.percent)}%)` : dimension === 'eligibleFare' ? 'Dasar Ongkir' : 'Total Order'}
            </text>
          </svg>

          <div className="bi-mix-list">
            {segments.map((seg) => (
              <button
                key={seg.code}
                type="button"
                className={hoveredSvc === seg.code ? 'bi-mix-row is-active' : 'bi-mix-row'}
                onMouseEnter={() => setHoveredSvc(seg.code)}
                onMouseLeave={() => setHoveredSvc(null)}
                onClick={() => setHoveredSvc(hoveredSvc === seg.code ? null : seg.code)}
              >
                <div className="bi-mix-row-top">
                  <span className="bi-mix-name">
                    <i style={{ backgroundColor: seg.color }} aria-hidden="true" />
                    {seg.label}
                  </span>
                  <span className="bi-mix-val tabular-nums">
                    {formatFull(seg.value)} <em>({percentFmt.format(seg.percent)}%)</em>
                  </span>
                </div>
                <div className="bi-mix-track" aria-hidden="true">
                  <div className="bi-mix-fill" style={{ width: `${Math.max(2, seg.percent)}%`, backgroundColor: seg.color }} />
                </div>
              </button>
            ))}
          </div>
        </div>
      )}
    </article>
  );
}

export function BiFinanceSplitChart({ rows }) {
  const summary = useMemo(() => {
    const byService = new Map();
    let totalFare = 0;
    let totalCommission = 0;
    let totalDriver = 0;
    let totalCash = 0;

    for (const row of rows) {
      const code = row.serviceCode || 'LAINNYA';
      const prev = byService.get(code) ?? { code, fare: 0, commission: 0, driver: 0, cash: 0 };
      const fare = Number(row.eligibleFare ?? 0);
      const comm = Number(row.companyCommission ?? 0);
      const drv = Number(row.driverGrossEarnings ?? 0);
      const cash = Number(row.paidCash ?? 0);

      prev.fare += fare;
      prev.commission += comm;
      prev.driver += drv;
      prev.cash += cash;
      byService.set(code, prev);

      totalFare += fare;
      totalCommission += comm;
      totalDriver += drv;
      totalCash += cash;
    }

    const items = [...byService.values()].sort((a, b) => b.fare - a.fare);
    return { items, totalFare, totalCommission, totalDriver, totalCash };
  }, [rows]);

  const maxFare = Math.max(1, ...summary.items.map((i) => i.fare));
  const cashRatio = summary.totalFare > 0 ? (summary.totalCash / summary.totalFare) * 100 : 0;

  return (
    <article className="bi-panel-card">
      <div className="bi-card-head">
        <div>
          <h2>Struktur Bagi Hasil & Tunai Lunas</h2>
          <p className="bi-card-desc">Perbandingan simulasi bagian Driver (85%) dan komisi perusahaan (15%) per layanan.</p>
        </div>
      </div>

      {summary.totalFare === 0 ? (
        <p className="bi-empty-note">Belum ada nilai ongkir eligible pada rentang ini.</p>
      ) : (
        <>
          <div className="bi-finance-kpis">
            <div className="bi-fin-mini">
              <span>Hak Driver (85%)</span>
              <strong className="tabular-nums">{money.format(summary.totalDriver)}</strong>
            </div>
            <div className="bi-fin-mini">
              <span>Komisi (15%)</span>
              <strong className="tabular-nums is-accent">{money.format(summary.totalCommission)}</strong>
            </div>
            <div className="bi-fin-mini">
              <span>Tunai Lunas</span>
              <strong className="tabular-nums">{percentFmt.format(cashRatio)}%</strong>
            </div>
          </div>

          <div className="bi-split-list">
            {summary.items.map((item) => {
              const totalBarWidth = (item.fare / maxFare) * 100;
              const sumSplit = Math.max(1, item.driver + item.commission);
              const driverPct = (item.driver / sumSplit) * 100;
              const commPct = (item.commission / sumSplit) * 100;
              return (
                <div className="bi-split-row" key={item.code}>
                  <div className="bi-split-meta">
                    <span>{SERVICE_LABELS[item.code] ?? item.code}</span>
                    <span className="tabular-nums">{money.format(item.fare)}</span>
                  </div>
                  <div className="bi-split-track" title={`Driver: ${money.format(item.driver)} | Komisi: ${money.format(item.commission)}`}>
                    <div className="bi-split-bar" style={{ width: `${Math.max(4, totalBarWidth)}%` }}>
                      <span className="bi-split-driver" style={{ width: `${driverPct}%` }} />
                      <span className="bi-split-comm" style={{ width: `${commPct}%` }} />
                    </div>
                  </div>
                </div>
              );
            })}
          </div>

          <div className="bi-chart-legend" aria-label="Legenda bagi hasil">
            <span>
              <i style={{ backgroundColor: '#162b4d' }} aria-hidden="true" />
              Pendapatan Kotor Driver (85%)
            </span>
            <span>
              <i style={{ backgroundColor: '#b45309' }} aria-hidden="true" />
              Komisi Perusahaan (15%)
            </span>
          </div>
        </>
      )}
    </article>
  );
}

export function BiCompletionRateChart({ rows }) {
  const { items, overallRate, totalOrders, totalCompleted } = useMemo(() => {
    const byService = new Map();
    let sumTotal = 0;
    let sumDone = 0;

    for (const row of rows) {
      const code = row.serviceCode || 'LAINNYA';
      const prev = byService.get(code) ?? { code, total: 0, completed: 0 };
      const tot = Number(row.total ?? 0);
      const done = Number(row.completedPaidOrders ?? 0);
      prev.total += tot;
      prev.completed += done;
      byService.set(code, prev);
      sumTotal += tot;
      sumDone += done;
    }

    const list = [...byService.values()]
      .map((item) => ({
        ...item,
        rate: item.total > 0 ? (item.completed / item.total) * 100 : 0,
      }))
      .sort((a, b) => b.rate - a.rate);

    return {
      items: list,
      overallRate: sumTotal > 0 ? (sumDone / sumTotal) * 100 : 0,
      totalOrders: sumTotal,
      totalCompleted: sumDone,
    };
  }, [rows]);

  return (
    <article className="bi-panel-card">
      <div className="bi-card-head">
        <div>
          <h2>Rasio Selesai & Lunas per Layanan</h2>
          <p className="bi-card-desc">Efektivitas penyelesaian pesanan hingga pembayaran terkonfirmasi.</p>
        </div>
        {totalOrders > 0 ? (
          <div className="bi-pill-stat">
            <span>Rata-rata</span>
            <strong className="tabular-nums">{percentFmt.format(overallRate)}%</strong>
          </div>
        ) : null}
      </div>

      {totalOrders === 0 ? (
        <p className="bi-empty-note">Belum ada pesanan untuk dihitung rasio penyelesaiannya.</p>
      ) : (
        <>
          <div className="bi-bullet-list">
            {items.map((item) => {
              const color = SERVICE_COLORS[item.code] ?? '#59636E';
              return (
                <div className="bi-bullet-row" key={item.code}>
                  <div className="bi-bullet-head">
                    <span className="bi-mix-name">
                      <i style={{ backgroundColor: color }} aria-hidden="true" />
                      {SERVICE_LABELS[item.code] ?? item.code}
                    </span>
                    <span className="bi-bullet-stats tabular-nums">
                      <strong>{percentFmt.format(item.rate)}%</strong>
                      <span>({integer.format(item.completed)} / {integer.format(item.total)})</span>
                    </span>
                  </div>
                  <div className="bi-bullet-track" role="progressbar" aria-valuenow={Math.round(item.rate)} aria-valuemin={0} aria-valuemax={100} aria-label={`Rasio selesai ${SERVICE_LABELS[item.code] ?? item.code}`}>
                    <div className="bi-bullet-fill" style={{ width: `${Math.min(100, Math.max(2, item.rate))}%`, backgroundColor: color }} />
                  </div>
                </div>
              );
            })}
          </div>
          <p className="bi-footnote">
            Total {integer.format(totalCompleted)} dari {integer.format(totalOrders)} pesanan selesai dan lunas pada periode terpilih.
          </p>
        </>
      )}
    </article>
  );
}
