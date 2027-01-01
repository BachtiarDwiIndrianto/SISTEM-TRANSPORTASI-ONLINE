import 'dotenv/config';
import pg from 'pg';

const pool = new pg.Pool({ connectionString: process.env.DATABASE_URL, ssl: { rejectUnauthorized: false } });
const batch = 'coursework-fictitious-v1';
try {
  const { rows: totals } = await pool.query(`SELECT
    (SELECT COUNT(*)::int FROM orders WHERE idempotency_key LIKE $1) AS orders,
    (SELECT COUNT(*)::int FROM payments p JOIN orders o ON o.id=p.order_id WHERE o.idempotency_key LIKE $1) AS payments,
    (SELECT COUNT(*)::int FROM users WHERE email IN ('alya.maharani@example.com','fajar.ramadhan@example.com','nisa.oktaviani@example.com','rizky.firmansyah@example.com','putri.lestari@example.com','dimas.aditya@example.com','arif.setiawan@example.com','maya.puspitasari@example.com','yoga.pranata@example.com','intan.permatasari@example.com','rendi.kurnia@example.com','salsa.amelia@example.com')) AS users,
    (SELECT COUNT(*)::int FROM merchants WHERE seed_batch=$2) AS merchants,
    (SELECT COUNT(*)::int FROM menu_items m JOIN merchants x ON x.id=m.merchant_id WHERE x.seed_batch=$2) AS menus,
    (SELECT COUNT(*)::int FROM food_order_items f JOIN orders o ON o.id=f.order_id WHERE o.idempotency_key LIKE $1) AS food_items,
    (SELECT COUNT(*)::int FROM shipment_details s JOIN orders o ON o.id=s.order_id WHERE o.idempotency_key LIKE $1) AS shipments,
    (SELECT COUNT(*)::int FROM promo_redemptions r JOIN orders o ON o.id=r.order_id WHERE o.idempotency_key LIKE $1) AS redemptions,
    (SELECT COUNT(*)::int FROM wallet_transactions t JOIN customer_wallets w ON w.id=t.wallet_id JOIN users u ON u.id=w.user_id WHERE u.email IN ('alya.maharani@example.com','fajar.ramadhan@example.com','nisa.oktaviani@example.com','rizky.firmansyah@example.com','putri.lestari@example.com','dimas.aditya@example.com')) AS wallet_ledger,
    (SELECT COUNT(*)::int FROM orders o LEFT JOIN payments p ON p.order_id=o.id WHERE o.idempotency_key LIKE $1 AND (p.id IS NULL OR p.amount IS DISTINCT FROM COALESCE((o.fare_snapshot->>'payableTotal')::numeric, (o.fare_snapshot->>'totalFare')::numeric))) AS payment_mismatches,
    (SELECT COUNT(*)::int FROM promo_redemptions r JOIN orders o ON o.id=r.order_id WHERE o.idempotency_key LIKE $1 AND r.amount IS DISTINCT FROM COALESCE((o.fare_snapshot->>'promoDiscount')::numeric, (o.fare_snapshot->>'discount')::numeric)) AS promo_discount_mismatches,
    (SELECT COUNT(*)::int FROM payments p JOIN orders o ON o.id=p.order_id WHERE o.idempotency_key LIKE $1 AND p.is_simulated IS NOT TRUE) AS unmarked_simulated_payments,
    (SELECT COUNT(*)::int FROM customer_wallets w JOIN users u ON u.id=w.user_id WHERE u.email IN ('alya.maharani@example.com','fajar.ramadhan@example.com','nisa.oktaviani@example.com','rizky.firmansyah@example.com','putri.lestari@example.com','dimas.aditya@example.com') AND w.balance IS DISTINCT FROM COALESCE((SELECT SUM(CASE WHEN t.transaction_type IN ('TOP_UP','REFUND') THEN t.amount ELSE -t.amount END) FROM wallet_transactions t WHERE t.wallet_id=w.id),0)) AS wallet_mismatches` , [`${batch}:order:%`, batch]);
  const { rows: byService } = await pool.query(`SELECT service_code,status,COUNT(*)::int AS orders FROM orders WHERE idempotency_key LIKE $1 GROUP BY service_code,status ORDER BY service_code,status`, [`${batch}:order:%`]);
  const { rows: duplicateKeys } = await pool.query(`SELECT COUNT(*)::int AS count FROM (SELECT idempotency_key FROM orders WHERE idempotency_key LIKE $1 GROUP BY idempotency_key HAVING COUNT(*)>1) d`, [`${batch}:order:%`]);
  const result = totals[0];
  const valid = Number(result.orders) === 24 && Number(result.payments) === 24 && Number(result.payment_mismatches) === 0 && Number(result.promo_discount_mismatches) === 0 && Number(result.unmarked_simulated_payments) === 0 && Number(result.wallet_mismatches) === 0 && Number(duplicateKeys[0].count) === 0;
  console.log(JSON.stringify({ batch, totals: result, byService, duplicateOrderKeys: Number(duplicateKeys[0].count), valid }, null, 2));
  if (!valid) process.exitCode = 1;
} finally { await pool.end(); }
