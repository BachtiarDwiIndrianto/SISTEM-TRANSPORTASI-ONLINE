import { isMidtransRuntimeReady } from '../integrations/payments/midtrans.js';
import { calculateSaw } from '../utils/saw.js';

const KEBUMEN_DISTRICTS = Object.freeze([
  { name: 'Kec. Kebumen', lat: -7.670, lng: 109.654 },
  { name: 'Kec. Pejagoan', lat: -7.656, lng: 109.634 },
  { name: 'Kec. Alian', lat: -7.614, lng: 109.687 },
  { name: 'Kec. Klirong', lat: -7.721, lng: 109.619 },
  { name: 'Kec. Buluspesantren', lat: -7.756, lng: 109.671 },
  { name: 'Kec. Ambal', lat: -7.768, lng: 109.735 },
  { name: 'Kec. Mirit', lat: -7.775, lng: 109.811 },
  { name: 'Kec. Kutowinangun', lat: -7.717, lng: 109.735 },
  { name: 'Kec. Prembun', lat: -7.727, lng: 109.798 },
  { name: 'Kec. Bonorowo', lat: -7.754, lng: 109.811 },
  { name: 'Kec. Padureso', lat: -7.669, lng: 109.805 },
  { name: 'Kec. Poncowarno', lat: -7.665, lng: 109.749 },
  { name: 'Kec. Karangsambung', lat: -7.542, lng: 109.675 },
  { name: 'Kec. Sadang', lat: -7.515, lng: 109.734 },
  { name: 'Kec. Karanggayam', lat: -7.568, lng: 109.591 },
  { name: 'Kec. Sruweng', lat: -7.638, lng: 109.588 },
  { name: 'Kec. Adimulyo', lat: -7.684, lng: 109.566 },
  { name: 'Kec. Petanahan', lat: -7.743, lng: 109.567 },
  { name: 'Kec. Puring', lat: -7.754, lng: 109.495 },
  { name: 'Kec. Kuwarasan', lat: -7.694, lng: 109.506 },
  { name: 'Kec. Karanganyar', lat: -7.634, lng: 109.546 },
  { name: 'Kec. Gombong', lat: -7.608, lng: 109.512 },
  { name: 'Kec. Sempor', lat: -7.558, lng: 109.506 },
  { name: 'Kec. Rowokele', lat: -7.607, lng: 109.439 },
  { name: 'Kec. Buayan', lat: -7.674, lng: 109.455 },
  { name: 'Kec. Ayah', lat: -7.699, lng: 109.403 },
]);

function assignKebumenDistrictNames(rawAreas) {
  const used = new Set();
  const names = new Map();
  const isKebumen = (lat, lng) => lat >= -7.88 && lat <= -7.42 && lng >= 109.35 && lng <= 109.92;

  const pickNearest = (lat, lng) => {
    const candidates = KEBUMEN_DISTRICTS.filter((d) => !used.has(d.name));
    const pool = candidates.length > 0 ? candidates : KEBUMEN_DISTRICTS;
    let best = pool[0];
    let bestDist = Infinity;
    for (const d of pool) {
      const dist = (lat - d.lat) ** 2 + (lng - d.lng) ** 2;
      if (dist < bestDist) {
        bestDist = dist;
        best = d;
      }
    }
    return best.name;
  };

  for (const area of rawAreas) {
    const lat = area.latCell / 20;
    const lng = area.lngCell / 20;
    if (!isKebumen(lat, lng)) continue;
    const key = `${area.latCell},${area.lngCell}`;
    const name = pickNearest(lat, lng);
    used.add(name);
    names.set(key, name);
  }

  for (const area of rawAreas) {
    const key = `${area.latCell},${area.lngCell}`;
    if (names.has(key)) continue;
    const candidates = KEBUMEN_DISTRICTS.filter((d) => !used.has(d.name));
    const pool = candidates.length > 0 ? candidates : KEBUMEN_DISTRICTS;
    const hash = Math.abs(area.latCell * 31 + area.lngCell * 17);
    const chosen = pool[hash % pool.length].name;
    used.add(chosen);
    names.set(key, chosen);
  }

  return names;
}

const GROUP_INTERVALS = Object.freeze({
  day: 'day',
  week: 'week',
  month: 'month',
});

export async function getManagerDashboard({ db, req }) {
  const { from, to } = req.validated?.query ?? {};
  const start = from ?? new Date(new Date().setHours(0, 0, 0, 0)).toISOString();
  const end = to ?? new Date().toISOString();
  const [[summaryRows], [statusRows], [serviceRows]] = await Promise.all([
    db.query(
      `SELECT COUNT(*) AS total_orders,
              COUNT(*) FILTER (WHERE status IN ('CREATED', 'SEARCHING', 'ACCEPTED', 'DRIVER_EN_ROUTE', 'IN_TRIP')) AS active_orders,
              COUNT(*) FILTER (WHERE status = 'COMPLETED') AS completed_period,
              COUNT(*) FILTER (WHERE status IN ('CANCELLED', 'NO_DRIVER')) AS unsuccessful_orders,
              COALESCE((SELECT SUM(p.amount) FROM payments p JOIN orders po ON po.id = p.order_id
                 WHERE p.method = 'CASH' AND po.created_at >= $1 AND po.created_at < $2), 0) AS gross_cash,
              COALESCE((SELECT SUM(p.amount) FROM payments p JOIN orders po ON po.id = p.order_id
                 WHERE p.method = 'CASH' AND p.status = 'PAID' AND po.created_at >= $1 AND po.created_at < $2), 0) AS paid_cash,
              COALESCE((SELECT SUM(p.amount) FROM payments p JOIN orders po ON po.id = p.order_id
                 WHERE p.method = 'CASH' AND p.status IN ('PENDING', 'UNPAID') AND po.created_at >= $1 AND po.created_at < $2), 0) AS pending_cash
         FROM orders WHERE created_at >= $1 AND created_at < $2`, [start, end]
    ),
    db.query(
      `SELECT status, COUNT(*) AS total
         FROM orders WHERE created_at >= $1 AND created_at < $2
        GROUP BY status
        ORDER BY status`, [start, end]
    ),
    db.query(
      `SELECT service_code AS "serviceCode", COUNT(*) AS total
         FROM orders WHERE created_at >= $1 AND created_at < $2
        GROUP BY service_code
        ORDER BY service_code`, [start, end]
    ),
  ]);

  const summary = summaryRows[0] ?? {};
  return {
    data: {
      totalOrders: Number(summary.total_orders ?? 0),
      activeOrders: Number(summary.active_orders ?? 0),
      completedToday: Number(summary.completed_period ?? 0),
      unsuccessfulOrders: Number(summary.unsuccessful_orders ?? 0),
      grossCash: Number(summary.gross_cash ?? 0),
      paidCash: Number(summary.paid_cash ?? 0),
      pendingCash: Number(summary.pending_cash ?? 0),
      period: { from: start, to: end },
      byStatus: statusRows.map((row) => ({
        status: row.status,
        total: Number(row.total),
      })),
      byService: serviceRows.map((row) => ({
        serviceCode: row.serviceCode,
        total: Number(row.total),
      })),
      financialMetrics: 'COMMISSION_AND_NET_GATED',
    },
  };
}

export async function getManagerDriverAnalytics({ db, req }) {
  const { from, to } = req.validated.query;
  const [[summary], [verification], [activity]] = await Promise.all([
    db.query(`SELECT COUNT(*) FILTER (WHERE verification_status = 'APPROVED') AS approved,
                     COUNT(*) FILTER (WHERE availability_status = 'ONLINE' AND verification_status = 'APPROVED') AS online
                FROM drivers`),
    db.query(`SELECT verification_status AS status, COUNT(*) AS total FROM drivers GROUP BY verification_status ORDER BY verification_status`),
    db.query(`SELECT COUNT(DISTINCT driver_id) AS active_drivers, COUNT(*) AS completed_trips
                FROM orders WHERE status = 'COMPLETED' AND driver_id IS NOT NULL AND created_at >= $1 AND created_at < $2`, [from, to]),
  ]);
  const active = Number(activity[0]?.active_drivers ?? 0);
  const trips = Number(activity[0]?.completed_trips ?? 0);
  return { data: { from, to, approvedDrivers: Number(summary[0]?.approved ?? 0), onlineDrivers: Number(summary[0]?.online ?? 0), activeDriversInPeriod: active, completedTrips: trips, averageCompletedTripsPerActiveDriver: active === 0 ? null : Number((trips / active).toFixed(1)), verificationDistribution: verification.map((row) => ({ status: row.status, total: Number(row.total) })) } };
}

export async function getManagerCustomerAnalytics({ db, req }) {
  const { from, to } = req.validated.query;
  const periodMs = Math.max(86_400_000, Date.parse(to) - Date.parse(from));
  const prevFrom = new Date(Date.parse(from) - periodMs).toISOString();
  const [[summary]] = await Promise.all([
    db.query(
      `WITH current_orders AS (
         SELECT customer_id, COUNT(*)::int AS order_count
           FROM orders
          WHERE created_at >= $1 AND created_at < $2
          GROUP BY customer_id
       ),
       previous_customers AS (
         SELECT DISTINCT customer_id
           FROM orders
          WHERE created_at >= $3 AND created_at < $1
       ),
       first_orders AS (
         SELECT customer_id, MIN(created_at) AS first_order_at
           FROM orders
          GROUP BY customer_id
       )
       SELECT (SELECT COUNT(*) FROM users WHERE role = 'customer' AND account_status = 'ACTIVE') AS active_customers,
              (SELECT COUNT(*) FROM first_orders WHERE first_order_at >= $1 AND first_order_at < $2) AS new_customers,
              (SELECT COUNT(*) FROM current_orders) AS ordering_customers,
              (SELECT COALESCE(SUM(order_count), 0) FROM current_orders) AS orders,
              (SELECT COUNT(*) FROM orders WHERE created_at >= $1 AND created_at < $2 AND status IN ('CANCELLED', 'NO_DRIVER')) AS unsuccessful_orders,
              (SELECT COUNT(*) FROM current_orders c JOIN previous_customers p ON p.customer_id = c.customer_id) AS retained_customers,
              (SELECT COUNT(*) FROM previous_customers) AS previous_period_customers,
              (SELECT COUNT(*) FROM current_orders WHERE order_count >= 2) AS repeat_customers,
              (SELECT COUNT(*) FROM current_orders WHERE order_count = 1) AS seg_1,
              (SELECT COUNT(*) FROM current_orders WHERE order_count BETWEEN 2 AND 3) AS seg_2_3,
              (SELECT COUNT(*) FROM current_orders WHERE order_count >= 4) AS seg_4_plus`,
      [from, to, prevFrom]
    ),
  ]);
  const row = summary[0] ?? {};
  const orderingCustomers = Number(row.ordering_customers ?? 0);
  const orders = Number(row.orders ?? 0);
  const unsuccessfulOrders = Number(row.unsuccessful_orders ?? 0);
  const retainedCustomers = Number(row.retained_customers ?? 0);
  const previousPeriodCustomers = Number(row.previous_period_customers ?? 0);
  const repeatCustomers = Number(row.repeat_customers ?? 0);
  const frequencySegments = orderingCustomers === 0
    ? []
    : [
        { segment: '1 pesanan', customerCount: Number(row.seg_1 ?? 0) },
        { segment: '2-3 pesanan', customerCount: Number(row.seg_2_3 ?? 0) },
        { segment: '4+ pesanan', customerCount: Number(row.seg_4_plus ?? 0) },
      ];
  return {
    data: {
      from,
      to,
      activeCustomers: Number(row.active_customers ?? 0),
      newCustomers: Number(row.new_customers ?? 0),
      orderingCustomers,
      orders,
      unsuccessfulOrders,
      unsuccessfulRate: orders === 0 ? null : Number((unsuccessfulOrders / orders * 100).toFixed(1)),
      returningCustomers: retainedCustomers,
      retainedCustomers,
      previousPeriodCustomers,
      repeatCustomers,
      repeatCustomerRate: orderingCustomers === 0 ? null : Number((repeatCustomers / orderingCustomers * 100).toFixed(1)),
      retentionRate: previousPeriodCustomers === 0 ? null : Number((retainedCustomers / previousPeriodCustomers * 100).toFixed(1)),
      averageOrdersPerActiveCustomer: orderingCustomers === 0 ? 0 : Number((orders / orderingCustomers).toFixed(2)),
      frequencySegments,
      definitions: {
        activeCustomers: 'Akun role customer dengan status ACTIVE saat ini.',
        newCustomers: 'Pelanggan dengan pesanan pertama tercatat pada rentang UTC yang dipilih.',
        orderingCustomers: 'Pelanggan unik dengan pesanan pada rentang UTC yang dipilih.',
        unsuccessfulRate: 'Persentase pesanan berstatus CANCELLED atau NO_DRIVER pada rentang UTC.',
      },
    },
  };
}

export async function getManagerAreaPriority({ db, req }) {
  const { from, to } = req.validated.query;
  const [rows] = await db.query(
    `WITH accepted AS (
       SELECT order_id, MIN(created_at) AS accepted_at
         FROM order_status_history
        WHERE to_status IN ('ACCEPTED', 'DRIVER_ASSIGNED')
        GROUP BY order_id
     ), area_orders AS (
       SELECT ROUND(o.pickup_lat * 20)::int AS lat_cell,
              ROUND(o.pickup_lng * 20)::int AS lng_cell,
              o.status, o.driver_id, o.created_at, a.accepted_at
         FROM orders o LEFT JOIN accepted a ON a.order_id = o.id
        WHERE o.created_at >= $1::timestamptz AND o.created_at < $2::timestamptz
          AND o.pickup_lat IS NOT NULL AND o.pickup_lng IS NOT NULL
     )
     SELECT lat_cell, lng_cell, COUNT(*) AS orders,
            COUNT(*) FILTER (WHERE status = 'COMPLETED') AS completed,
            COUNT(*) FILTER (WHERE status IN ('CANCELLED', 'NO_DRIVER')) AS unsuccessful,
            COUNT(DISTINCT driver_id) FILTER (WHERE driver_id IS NOT NULL) AS active_drivers,
            COUNT(*) FILTER (WHERE accepted_at IS NOT NULL) AS accepted_samples,
            AVG(EXTRACT(EPOCH FROM (accepted_at - created_at)) / 60)
              FILTER (WHERE accepted_at IS NOT NULL) AS average_wait_minutes
       FROM area_orders
      GROUP BY lat_cell, lng_cell
      ORDER BY orders DESC, lat_cell, lng_cell`,
    [from, to]
  );

  const rawAreas = rows.map((row) => ({
    latCell: Number(row.lat_cell),
    lngCell: Number(row.lng_cell),
    orders: Number(row.orders),
    completed: Number(row.completed),
    unsuccessful: Number(row.unsuccessful),
    activeDrivers: Number(row.active_drivers),
    acceptedSamples: Number(row.accepted_samples),
    averageWaitMinutes: row.average_wait_minutes == null ? null : Number(row.average_wait_minutes),
  }));
  const longestObservedWait = Math.max(0, ...rawAreas.map((area) => area.averageWaitMinutes ?? 0));
  const zoneNames = assignKebumenDistrictNames(rawAreas);
  const alternatives = rawAreas.map((area) => {
    const key = `${area.latCell},${area.lngCell}`;
    return {
      key,
      name: zoneNames.get(key) ?? `Zona ${area.latCell}, ${area.lngCell}`,
      values: {
        demand: area.orders,
        completion: area.orders === 0 ? 0 : area.completed / area.orders * 100,
        cancellation: area.orders === 0 ? 0 : area.unsuccessful / area.orders * 100,
        wait: area.averageWaitMinutes ?? longestObservedWait + 1,
        drivers: area.activeDrivers,
      },
    };
  });
  const criteria = [
    { key: 'demand', weight: 0.25, type: 'benefit' },
    { key: 'completion', weight: 0.25, type: 'benefit' },
    { key: 'cancellation', weight: 0.2, type: 'cost' },
    { key: 'wait', weight: 0.15, type: 'cost' },
    { key: 'drivers', weight: 0.15, type: 'benefit' },
  ];
  const ranked = calculateSaw(alternatives, criteria);
  const rankedByKey = new Map(ranked.map((area) => [area.key, area]));
  const data = rawAreas.map((area) => {
    const key = `${area.latCell},${area.lngCell}`;
    const name = zoneNames.get(key) ?? `Zona ${area.latCell}, ${area.lngCell}`;
    return {
      ...area,
      name,
      center: { latitude: area.latCell / 20, longitude: area.lngCell / 20 },
      completionRate: area.orders === 0 ? 0 : Number((area.completed / area.orders * 100).toFixed(1)),
      cancellationRate: area.orders === 0 ? 0 : Number((area.unsuccessful / area.orders * 100).toFixed(1)),
      averageWaitMinutes: area.averageWaitMinutes == null ? null : Number(area.averageWaitMinutes.toFixed(1)),
      normalizedValues: rankedByKey.get(key)?.normalizedValues ?? null,
      weightedValues: rankedByKey.get(key)?.weightedValues ?? null,
      score: rankedByKey.get(key)?.score ?? null,
      rank: rankedByKey.get(key)?.rank ?? null,
    };
  }).sort((left, right) => (left.rank ?? Number.MAX_SAFE_INTEGER) - (right.rank ?? Number.MAX_SAFE_INTEGER));

  return {
    data,
    meta: {
      from,
      to,
      method: 'SAW',
      source: 'orders + order_status_history',
      zoneSizeDegrees: 0.05,
      criteria: [
        { key: 'demand', label: 'Jumlah pesanan', weight: 0.25, type: 'benefit' },
        { key: 'completion', label: 'Tingkat penyelesaian', weight: 0.25, type: 'benefit' },
        { key: 'cancellation', label: 'Tingkat pembatalan dan tanpa driver', weight: 0.2, type: 'cost' },
        { key: 'wait', label: 'Waktu sampai Driver menerima', weight: 0.15, type: 'cost' },
        { key: 'drivers', label: 'Jumlah Driver yang melayani', weight: 0.15, type: 'benefit' },
      ],
      limitations: ['Zona dibuat dari grid koordinat titik jemput, bukan batas administratif.', 'Waktu tunggu hanya dihitung dari pesanan yang memiliki status penerimaan Driver.'],
    },
  };
}

export async function getManagerRevenueReport({ db, req }) {
  const { from, to, groupBy = 'day' } = req.validated.query;
  const interval = GROUP_INTERVALS[groupBy] ?? GROUP_INTERVALS.day;
  const eligibleFare = `CASE WHEN o.service_code IN ('FOOD', 'DELIVERY')
    THEN COALESCE((o.fare_snapshot->>'deliveryFare')::numeric, 0)
    ELSE COALESCE((o.fare_snapshot->>'grossTotal')::numeric, (o.fare_snapshot->>'totalFare')::numeric, 0) END`;
  const [rows] = await db.query(
    `SELECT date_trunc('${interval}', o.created_at) AS period,
            COUNT(*) FILTER (WHERE o.status = 'COMPLETED') AS completed,
            COUNT(*) FILTER (WHERE o.status = 'CANCELLED') AS cancelled,
            COUNT(*) FILTER (WHERE o.status = 'NO_DRIVER') AS no_driver,
            COALESCE(SUM(p.cash_amount), 0) AS gross_cash,
            COALESCE(SUM(p.paid_cash), 0) AS paid_cash,
            COALESCE(SUM(p.pending_cash), 0) AS pending_cash,
            COALESCE(SUM(p.paid_total), 0) AS paid_total,
            COALESCE(SUM(CASE WHEN e.driver_net IS NOT NULL THEN ${eligibleFare} - e.driver_net ELSE 0 END), 0) AS company_commission,
            COALESCE(SUM(e.driver_net), 0) AS driver_net_income,
            COUNT(*) FILTER (WHERE e.driver_net IS NOT NULL) AS settled_orders
       FROM orders o
       LEFT JOIN (SELECT order_id,
                         SUM(amount) FILTER (WHERE method = 'CASH') AS cash_amount,
                         SUM(amount) FILTER (WHERE method = 'CASH' AND status = 'PAID') AS paid_cash,
                         SUM(amount) FILTER (WHERE method = 'CASH' AND status IN ('PENDING', 'UNPAID')) AS pending_cash,
                         SUM(amount) FILTER (WHERE status = 'PAID') AS paid_total
                    FROM payments GROUP BY order_id) p ON p.order_id = o.id
       LEFT JOIN (SELECT order_id, MAX(amount) AS driver_net FROM driver_earnings WHERE status = 'CONFIRMED' GROUP BY order_id) e ON e.order_id = o.id
      WHERE o.created_at >= $1::timestamptz AND o.created_at < $2::timestamptz
      GROUP BY date_trunc('${interval}', o.created_at) ORDER BY period DESC`, [from, to]
  );
  return { data: rows.map((row) => ({ period: row.period, completed: Number(row.completed), cancelled: Number(row.cancelled), noDriver: Number(row.no_driver), grossCash: Number(row.gross_cash), paidCash: Number(row.paid_cash), pendingCash: Number(row.pending_cash), paidTotal: Number(row.paid_total), companyCommission: Number(row.company_commission), driverNetIncome: Number(row.driver_net_income), settledOrders: Number(row.settled_orders) })), meta: { from, to, groupBy, commissionRate: 0.15, driverShareRate: 0.85, financialDefinitions: { grossCash: 'Jumlah pembayaran method CASH sebelum memperhitungkan status lunas.', paidCash: 'Pembayaran CASH dengan status PAID.', pendingCash: 'Pembayaran CASH berstatus PENDING atau UNPAID.', paidTotal: 'Semua metode pembayaran dengan status PAID.', commission: '15% dari tarif eligible sebelum Promo untuk order selesai dan lunas.', driverNetIncome: 'Tarif eligible dikurangi komisi perusahaan; Promo tidak mengurangi bagian Driver.', settlement: 'Nominal hanya muncul setelah layanan selesai dan pembayaran berstatus PAID.' } } };
}

export async function getManagerCompanyReport({ db, req }) {
  const { from, to, groupBy = 'day', page = 1, limit = 50 } = req.validated.query;
  const interval = GROUP_INTERVALS[groupBy] ?? GROUP_INTERVALS.day;
  const eligibleFare = `CASE WHEN o.service_code IN ('FOOD', 'DELIVERY')
    THEN COALESCE((o.fare_snapshot->>'deliveryFare')::numeric, 0)
    ELSE COALESCE((o.fare_snapshot->>'grossTotal')::numeric, (o.fare_snapshot->>'totalFare')::numeric, 0) END`;
  const [rows] = await db.query(
    `SELECT date_trunc('${interval}', o.created_at) AS period,
            COUNT(*) FILTER (WHERE o.status = 'COMPLETED') AS completed,
            COUNT(*) FILTER (WHERE o.status = 'CANCELLED') AS cancelled,
            COUNT(*) FILTER (WHERE o.status = 'NO_DRIVER') AS no_driver,
            COALESCE(SUM(p.cash_amount), 0) AS gross_cash,
            COALESCE(SUM(p.paid_total), 0) AS paid_total,
            COALESCE(SUM(CASE WHEN e.driver_net IS NOT NULL THEN ${eligibleFare} - e.driver_net ELSE 0 END), 0) AS company_commission,
            COALESCE(SUM(e.driver_net), 0) AS driver_net_income
       FROM orders o
       LEFT JOIN (SELECT order_id, SUM(amount) FILTER (WHERE method = 'CASH') AS cash_amount,
                         SUM(amount) FILTER (WHERE status = 'PAID') AS paid_total
                    FROM payments GROUP BY order_id) p ON p.order_id = o.id
       LEFT JOIN (SELECT order_id, MAX(amount) AS driver_net FROM driver_earnings WHERE status = 'CONFIRMED' GROUP BY order_id) e ON e.order_id = o.id
      WHERE o.created_at >= $1::timestamptz AND o.created_at < $2::timestamptz
      GROUP BY date_trunc('${interval}', o.created_at) ORDER BY period DESC LIMIT $3 OFFSET $4`, [from, to, limit, (page - 1) * limit]
  );
  return { data: rows.map((row) => ({ period: row.period, completed: Number(row.completed), cancelled: Number(row.cancelled), noDriver: Number(row.no_driver), grossCash: Number(row.gross_cash), paidTotal: Number(row.paid_total), companyCommission: Number(row.company_commission), driverNetIncome: Number(row.driver_net_income) })), meta: { from, to, groupBy, page, limit, commissionRate: 0.15, driverShareRate: 0.85, commissionStatus: 'TD-15_BASELINE_APPROVED', exportStatus: 'GATED_TD_10' } };
}

export async function getManagerNotifications({ db, req }) {
  const { page = 1, limit = 50 } = req.validated?.query ?? {};
  const [users] = await db.query(`SELECT id FROM users WHERE public_id = $1 AND role = 'manager'`, [req.auth.userId]);
  if (!users[0]) return { data: [], meta: { page, limit, total: 0 } };
  const [[countRows], [rows]] = await Promise.all([
    db.query(`SELECT COUNT(*) AS total FROM notifications WHERE user_id = $1`, [users[0].id]),
    db.query(`SELECT id, type, title, body, payload, read_at, created_at FROM notifications WHERE user_id = $1 ORDER BY created_at DESC LIMIT $2 OFFSET $3`, [users[0].id, limit, (page - 1) * limit]),
  ]);
  return { data: rows.map((row) => ({ id: String(row.id), type: row.type, title: row.title, body: row.body, payload: row.payload, readAt: row.read_at, createdAt: row.created_at })), meta: { page, limit, total: Number(countRows[0]?.total ?? 0) } };
}

export async function getManagerMerchantPerformance({ db, req }) {
  const { from, to } = req.validated.query;
  const config = req.app?.locals?.config;
  const simulationMode = !config?.isProduction && Boolean(config?.runtime?.allowLocalPaymentMock);
  const foodOrderingEnabled = Boolean(
    config?.runtime?.allowFoodDeliveryCheckout &&
    config?.integrations?.mapProvider === 'osrm' &&
    config?.integrations?.mapRoutingBaseUrl &&
    (simulationMode || (config?.runtime?.allowCr001PilotActivation && isMidtransRuntimeReady(config)))
  );
  const [[summary], [merchants]] = await Promise.all([
    db.query(`SELECT COUNT(*) FILTER (WHERE is_active_for_new_orders) AS active_merchants FROM merchants`),
    db.query(`SELECT m.id, m.name,
                     COUNT(DISTINCT o.id) AS total_orders,
                     COUNT(DISTINCT o.id) FILTER (WHERE o.status IN ('COMPLETED', 'DELIVERED')) AS completed_orders,
                     COUNT(DISTINCT o.id) FILTER (WHERE o.status NOT IN ('COMPLETED', 'DELIVERED', 'CANCELLED', 'NO_DRIVER')) AS open_orders
                FROM merchants m LEFT JOIN menu_items mi ON mi.merchant_id = m.id
                LEFT JOIN food_order_items foi ON foi.menu_item_id = mi.id
                LEFT JOIN orders o ON o.id = foi.order_id AND o.service_code = 'FOOD' AND o.created_at >= $1 AND o.created_at < $2
               GROUP BY m.id ORDER BY total_orders DESC, m.name`, [from, to]),
  ]);
  const totalOrders = merchants.reduce((sum, row) => sum + Number(row.total_orders), 0);
  const completed = merchants.reduce((sum, row) => sum + Number(row.completed_orders), 0);
  return { data: { from, to, activeMerchants: Number(summary[0]?.active_merchants ?? 0), foodOrders: totalOrders, completionRate: totalOrders === 0 ? null : Number((completed / totalOrders * 100).toFixed(1)), merchants: merchants.map((row) => ({ merchantId: String(row.id), merchantName: row.name, totalOrders: Number(row.total_orders), completedOrders: Number(row.completed_orders), openOrders: Number(row.open_orders) })) }, meta: { source: 'orders + merchants + menu_items + food_order_items', foodOrderingEnabled, simulationMode: simulationMode && foodOrderingEnabled } };
}

export async function getManagerPromoPerformance({ db, req }) {
  const { from, to } = req.validated.query;
  const [[summary], [byDay], [byPromo]] = await Promise.all([
    db.query(
      `SELECT COUNT(*) FILTER (WHERE r.status = 'CAPTURED') AS captured_redemptions,
              COUNT(*) FILTER (WHERE r.status = 'RESERVED') AS reserved_redemptions,
              COUNT(*) FILTER (WHERE r.status = 'REVERSED') AS reversed_redemptions,
              COUNT(DISTINCT r.order_id) FILTER (WHERE r.status = 'CAPTURED') AS orders_with_promo,
              COALESCE(SUM(r.amount) FILTER (WHERE r.status = 'CAPTURED'), 0) AS captured_discount,
              COALESCE(SUM(r.amount) FILTER (WHERE r.status = 'RESERVED'), 0) AS reserved_discount
         FROM promo_redemptions r JOIN orders o ON o.id = r.order_id
        WHERE o.created_at >= $1::timestamptz AND o.created_at < $2::timestamptz`,
      [from, to]
    ),
    db.query(
      `SELECT date_trunc('day', o.created_at) AS period,
              COUNT(*) FILTER (WHERE r.status = 'CAPTURED') AS redemptions,
              COUNT(DISTINCT r.order_id) FILTER (WHERE r.status = 'CAPTURED') AS orders,
              COALESCE(SUM(r.amount) FILTER (WHERE r.status = 'CAPTURED'), 0) AS discount
         FROM promo_redemptions r JOIN orders o ON o.id = r.order_id
        WHERE o.created_at >= $1::timestamptz AND o.created_at < $2::timestamptz
        GROUP BY date_trunc('day', o.created_at) ORDER BY period`,
      [from, to]
    ),
    db.query(
      `SELECT p.code, p.title,
              COUNT(*) FILTER (WHERE r.status = 'CAPTURED') AS redemptions,
              COUNT(DISTINCT r.order_id) FILTER (WHERE r.status = 'CAPTURED') AS orders,
              COALESCE(SUM(r.amount) FILTER (WHERE r.status = 'CAPTURED'), 0) AS discount,
              COUNT(*) FILTER (WHERE r.status = 'RESERVED') AS pending
         FROM promos p JOIN promo_redemptions r ON r.promo_id = p.id
         JOIN orders o ON o.id = r.order_id
        WHERE o.created_at >= $1::timestamptz AND o.created_at < $2::timestamptz
         GROUP BY p.id, p.code, p.title ORDER BY discount DESC, redemptions DESC, p.code`,
      [from, to]
    ),
  ]);
  const row = summary[0] ?? {};
  return {
    data: {
      from,
      to,
      capturedRedemptions: Number(row.captured_redemptions ?? 0),
      reservedRedemptions: Number(row.reserved_redemptions ?? 0),
      reversedRedemptions: Number(row.reversed_redemptions ?? 0),
      ordersWithPromo: Number(row.orders_with_promo ?? 0),
      capturedDiscount: Number(row.captured_discount ?? 0),
      reservedDiscount: Number(row.reserved_discount ?? 0),
      byDay: byDay.map((item) => ({ period: item.period, redemptions: Number(item.redemptions), orders: Number(item.orders), discount: Number(item.discount) })),
      byPromo: byPromo.map((item) => ({ code: item.code, title: item.title, redemptions: Number(item.redemptions), orders: Number(item.orders), discount: Number(item.discount), pending: Number(item.pending) })),
      definitions: {
        captured: 'Promo yang sudah dibayar dan pesanan selesai/terkirim.',
        reserved: 'Promo pada pesanan yang belum menyelesaikan pembayaran dan layanan.',
        reversed: 'Promo yang dibalik setelah refund penuh.',
        discount: 'Nilai diskon dari promo_redemptions, bukan estimasi terpisah.',
      },
    },
    meta: { source: 'promo_redemptions + promos + orders', privacy: 'aggregated' },
  };
}

export async function getManagerTransactionReport({ db, req }) {
  const { from, to, groupBy = 'day', serviceCode, page = 1, limit = 20 } =
    req.validated?.query ?? {};
  const interval = GROUP_INTERVALS[groupBy] ?? GROUP_INTERVALS.day;
  const params = [from, to];
  const serviceFilter = serviceCode ? 'AND service_code = $3' : '';
  if (serviceCode) params.push(serviceCode);
  params.push(limit, (page - 1) * limit);

  const currentStart = new Date(`${String(from).slice(0, 10)}T00:00:00Z`);
  const currentEnd = new Date(`${String(to).slice(0, 10)}T00:00:00Z`);
  const periodDays = Math.max(1, Math.floor((currentEnd - currentStart) / 86_400_000) + 1);
  const previousEnd = new Date(currentStart.getTime() - 86_400_000);
  const previousStart = new Date(previousEnd.getTime() - (periodDays - 1) * 86_400_000);
  const comparisonParams = [previousStart.toISOString().slice(0, 10), previousEnd.toISOString().slice(0, 10)];
  const comparisonFilter = serviceCode ? 'AND service_code = $3' : '';
  if (serviceCode) comparisonParams.push(serviceCode);

  const [[rows], [currentTotals], [previousTotals]] = await Promise.all([
    db.query(
    `SELECT date_trunc('${interval}', calendar_date::timestamp) AS period,
            service_code AS "serviceCode", service_name AS "serviceName",
            SUM(order_count) AS total,
            SUM(completed_paid_orders) AS "completedPaidOrders",
            SUM(cash_paid_amount) AS "paidCash",
            SUM(eligible_fare) AS "eligibleFare",
            SUM(company_commission) AS "companyCommission",
            SUM(driver_gross_earnings) AS "driverGrossEarnings",
            MAX(refreshed_at) AS "refreshedAt"
       FROM analytics.v_order_performance
      WHERE calendar_date >= $1::timestamptz::date
        AND calendar_date <= $2::timestamptz::date
        ${serviceFilter}
      GROUP BY date_trunc('${interval}', calendar_date::timestamp), service_code, service_name
      ORDER BY period DESC, service_code
      LIMIT $${params.length - 1} OFFSET $${params.length}`,
    params
    ),
    db.query(
      `SELECT COALESCE(SUM(order_count), 0) AS orders,
              COALESCE(SUM(company_commission), 0) AS commission
         FROM analytics.v_order_performance
        WHERE calendar_date >= $1::date AND calendar_date <= $2::date ${serviceFilter}`,
      [String(from).slice(0, 10), String(to).slice(0, 10), ...(serviceCode ? [serviceCode] : [])]
    ),
    db.query(
      `SELECT COALESCE(SUM(order_count), 0) AS orders,
              COALESCE(SUM(company_commission), 0) AS commission
         FROM analytics.v_order_performance
        WHERE calendar_date >= $1::date AND calendar_date <= $2::date ${comparisonFilter}`,
      comparisonParams
    ),
  ]);

  const current = currentTotals[0] ?? {};
  const previous = previousTotals[0] ?? {};
  const compareMetric = (key) => {
    const currentValue = Number(current[key] ?? 0);
    const previousValue = Number(previous[key] ?? 0);
    return {
      current: currentValue,
      previous: previousValue,
      change: currentValue - previousValue,
      changePercent: previousValue === 0 ? null : Number(((currentValue - previousValue) / previousValue * 100).toFixed(1)),
    };
  };

  return {
    data: rows.map((row) => ({
      period: row.period,
      serviceCode: row.serviceCode,
      serviceName: row.serviceName,
      total: Number(row.total),
      completedPaidOrders: Number(row.completedPaidOrders),
      paidCash: Number(row.paidCash),
      eligibleFare: Number(row.eligibleFare),
      companyCommission: Number(row.companyCommission),
      driverGrossEarnings: Number(row.driverGrossEarnings),
      refreshedAt: row.refreshedAt,
    })),
    meta: {
      page, limit, groupBy, from, to,
      source: 'analytics.v_order_performance', timezone: 'UTC',
      commissionRate: 0.15, driverShareRate: 0.85,
      comparison: {
        periodDays,
        current: { from: String(from).slice(0, 10), to: String(to).slice(0, 10) },
        previous: { from: previousStart.toISOString().slice(0, 10), to: previousEnd.toISOString().slice(0, 10) },
        orders: compareMetric('orders'),
        companyCommission: compareMetric('commission'),
      },
    },
  };
}

export async function getManagerWarehouseOverview({ db }) {
  const [[objects], [routines], [fact]] = await Promise.all([
    db.query(
      `SELECT table_name AS name, table_type AS type
         FROM information_schema.tables
        WHERE table_schema = 'analytics'
        ORDER BY table_type, table_name`
    ),
    db.query(
      `SELECT routine_name AS name, routine_type AS type
         FROM information_schema.routines
        WHERE routine_schema = 'analytics'
        ORDER BY routine_name`
    ),
    db.query(
      `SELECT COUNT(*)::int AS fact_rows,
              COALESCE(SUM(order_count), 0)::bigint AS total_orders,
              TO_CHAR(MIN(d.calendar_date), 'YYYY-MM-DD') AS earliest_date,
              TO_CHAR(MAX(d.calendar_date), 'YYYY-MM-DD') AS latest_date,
              MAX(f.refreshed_at) AS last_refreshed_at,
              COUNT(DISTINCT s.service_code)::int AS service_count
         FROM analytics.fact_order_daily f
         JOIN analytics.dim_date d USING (date_key)
         JOIN analytics.dim_service s USING (service_key)`
    ),
  ]);

  const countQueries = {
    dim_date: 'SELECT COUNT(*)::int AS rows FROM analytics.dim_date',
    dim_service: 'SELECT COUNT(*)::int AS rows FROM analytics.dim_service',
    fact_order_daily: 'SELECT COUNT(*)::int AS rows FROM analytics.fact_order_daily',
    v_order_performance: 'SELECT COUNT(*)::int AS rows FROM analytics.v_order_performance',
  };
  const counted = await Promise.all(
    objects
      .filter((obj) => countQueries[obj.name])
      .map(async (obj) => {
        const [countRows] = await db.query(countQueries[obj.name]);
        return {
          name: obj.name,
          type: obj.type,
          rowCount: Number(countRows[0]?.rows ?? 0),
        };
      })
  );

  const summary = fact[0] ?? {};
  return {
    data: {
      schema: 'analytics',
      objects: counted,
      routines: routines.map((row) => ({ name: row.name, type: row.type })),
      fact: {
        grain: '1 hari UTC x layanan x status order',
        rows: Number(summary.fact_rows ?? 0),
        totalOrders: Number(summary.total_orders ?? 0),
        earliestDate: summary.earliest_date ?? null,
        latestDate: summary.latest_date ?? null,
        lastRefreshedAt: summary.last_refreshed_at ?? null,
        serviceCount: Number(summary.service_count ?? 0),
      },
      privacy: 'Agregat harian tanpa identitas pelanggan atau driver',
    },
    meta: { source: 'information_schema + analytics.fact_order_daily', timezone: 'UTC' },
  };
}
