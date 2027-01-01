-- Analytical warehouse (PostgreSQL). Daily aggregate grain: date, service, order status.
-- Contains no customer/driver identifiers or contact details.
CREATE SCHEMA IF NOT EXISTS analytics;

CREATE TABLE IF NOT EXISTS analytics.dim_date (
  date_key INTEGER PRIMARY KEY,
  calendar_date DATE NOT NULL UNIQUE,
  year SMALLINT NOT NULL,
  quarter SMALLINT NOT NULL,
  month SMALLINT NOT NULL,
  week SMALLINT NOT NULL,
  day SMALLINT NOT NULL
);

CREATE TABLE IF NOT EXISTS analytics.dim_service (
  service_key SMALLINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  service_code VARCHAR(16) NOT NULL UNIQUE,
  service_name VARCHAR(64) NOT NULL
);

CREATE TABLE IF NOT EXISTS analytics.fact_order_daily (
  date_key INTEGER NOT NULL REFERENCES analytics.dim_date(date_key),
  service_key SMALLINT NOT NULL REFERENCES analytics.dim_service(service_key),
  order_status VARCHAR(32) NOT NULL,
  order_count BIGINT NOT NULL DEFAULT 0,
  cash_order_count BIGINT NOT NULL DEFAULT 0,
  cash_amount NUMERIC(14,2) NOT NULL DEFAULT 0,
  cash_paid_amount NUMERIC(14,2) NOT NULL DEFAULT 0,
  completed_paid_orders BIGINT NOT NULL DEFAULT 0,
  eligible_fare NUMERIC(14,2) NOT NULL DEFAULT 0,
  company_commission NUMERIC(14,2) NOT NULL DEFAULT 0,
  driver_gross_earnings NUMERIC(14,2) NOT NULL DEFAULT 0,
  refreshed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  PRIMARY KEY (date_key, service_key, order_status)
);

ALTER TABLE analytics.fact_order_daily ADD COLUMN IF NOT EXISTS completed_paid_orders BIGINT NOT NULL DEFAULT 0;
ALTER TABLE analytics.fact_order_daily ADD COLUMN IF NOT EXISTS eligible_fare NUMERIC(14,2) NOT NULL DEFAULT 0;
ALTER TABLE analytics.fact_order_daily ADD COLUMN IF NOT EXISTS company_commission NUMERIC(14,2) NOT NULL DEFAULT 0;
ALTER TABLE analytics.fact_order_daily ADD COLUMN IF NOT EXISTS driver_gross_earnings NUMERIC(14,2) NOT NULL DEFAULT 0;

INSERT INTO analytics.dim_service (service_code, service_name)
SELECT code, name FROM public.services
ON CONFLICT (service_code) DO UPDATE SET service_name = EXCLUDED.service_name;

-- Idempotent daily ETL. Run after each operational data load; replace the selected range.
CREATE OR REPLACE PROCEDURE analytics.refresh_order_daily(p_from DATE, p_to DATE)
LANGUAGE plpgsql AS $$
BEGIN
  IF p_from IS NULL OR p_to IS NULL OR p_to < p_from THEN
    RAISE EXCEPTION 'Invalid warehouse date range';
  END IF;
  INSERT INTO analytics.dim_service (service_code, service_name)
  SELECT code, name FROM public.services
  ON CONFLICT (service_code) DO UPDATE SET service_name = EXCLUDED.service_name;

  INSERT INTO analytics.dim_date (date_key, calendar_date, year, quarter, month, week, day)
  SELECT TO_CHAR(d::date, 'YYYYMMDD')::INTEGER, d::date,
         EXTRACT(YEAR FROM d)::SMALLINT, EXTRACT(QUARTER FROM d)::SMALLINT,
         EXTRACT(MONTH FROM d)::SMALLINT, EXTRACT(WEEK FROM d)::SMALLINT,
         EXTRACT(DAY FROM d)::SMALLINT
    FROM generate_series(p_from, p_to, INTERVAL '1 day') d
  ON CONFLICT (date_key) DO NOTHING;

  DELETE FROM analytics.fact_order_daily f
   USING analytics.dim_date d
   WHERE f.date_key = d.date_key AND d.calendar_date BETWEEN p_from AND p_to;

  INSERT INTO analytics.fact_order_daily
    (date_key, service_key, order_status, order_count, cash_order_count, cash_amount, cash_paid_amount,
     completed_paid_orders, eligible_fare, company_commission, driver_gross_earnings)
  SELECT TO_CHAR(o.created_at AT TIME ZONE 'UTC', 'YYYYMMDD')::INTEGER,
         s.service_key, o.status, COUNT(*),
         COUNT(*) FILTER (WHERE p.has_cash),
         COALESCE(SUM(p.cash_amount), 0),
         COALESCE(SUM(p.paid_cash_amount), 0),
         COUNT(*) FILTER (WHERE o.status IN ('COMPLETED', 'DELIVERED') AND
           p.paid_amount >= COALESCE((o.fare_snapshot->>'payableTotal')::NUMERIC, (o.fare_snapshot->>'totalFare')::NUMERIC, 0)),
         COALESCE(SUM(CASE WHEN o.status IN ('COMPLETED', 'DELIVERED') AND
           p.paid_amount >= COALESCE((o.fare_snapshot->>'payableTotal')::NUMERIC, (o.fare_snapshot->>'totalFare')::NUMERIC, 0)
           THEN CASE WHEN o.service_code IN ('FOOD', 'DELIVERY')
             THEN COALESCE((o.fare_snapshot->>'deliveryFare')::NUMERIC, 0)
             ELSE COALESCE((o.fare_snapshot->>'grossTotal')::NUMERIC, (o.fare_snapshot->>'totalFare')::NUMERIC, 0) END ELSE 0 END), 0),
         COALESCE(SUM(CASE WHEN o.status IN ('COMPLETED', 'DELIVERED') AND
           p.paid_amount >= COALESCE((o.fare_snapshot->>'payableTotal')::NUMERIC, (o.fare_snapshot->>'totalFare')::NUMERIC, 0)
           THEN ROUND(CASE WHEN o.service_code IN ('FOOD', 'DELIVERY')
             THEN COALESCE((o.fare_snapshot->>'deliveryFare')::NUMERIC, 0)
             ELSE COALESCE((o.fare_snapshot->>'grossTotal')::NUMERIC, (o.fare_snapshot->>'totalFare')::NUMERIC, 0) END * 0.15, 0) ELSE 0 END), 0),
         COALESCE(SUM(CASE WHEN o.status IN ('COMPLETED', 'DELIVERED') AND
           p.paid_amount >= COALESCE((o.fare_snapshot->>'payableTotal')::NUMERIC, (o.fare_snapshot->>'totalFare')::NUMERIC, 0)
           THEN ROUND(CASE WHEN o.service_code IN ('FOOD', 'DELIVERY')
             THEN COALESCE((o.fare_snapshot->>'deliveryFare')::NUMERIC, 0)
             ELSE COALESCE((o.fare_snapshot->>'grossTotal')::NUMERIC, (o.fare_snapshot->>'totalFare')::NUMERIC, 0) END -
           ROUND((CASE WHEN o.service_code IN ('FOOD', 'DELIVERY')
             THEN COALESCE((o.fare_snapshot->>'deliveryFare')::NUMERIC, 0)
             ELSE COALESCE((o.fare_snapshot->>'grossTotal')::NUMERIC, (o.fare_snapshot->>'totalFare')::NUMERIC, 0) END) * 0.15, 0) ELSE 0 END), 0)
    FROM public.orders o
    JOIN analytics.dim_service s ON s.service_code = o.service_code
    LEFT JOIN (
      SELECT order_id,
             SUM(amount) FILTER (WHERE method = 'CASH') AS cash_amount,
             SUM(amount) FILTER (WHERE method = 'CASH' AND status = 'PAID') AS paid_cash_amount,
             SUM(amount) FILTER (WHERE status = 'PAID') AS paid_amount,
             BOOL_OR(method = 'CASH') AS has_cash
        FROM public.payments GROUP BY order_id
    ) p ON p.order_id = o.id
   WHERE (o.created_at AT TIME ZONE 'UTC')::DATE BETWEEN p_from AND p_to
   GROUP BY 1, 2, 3;
END;
$$;

CREATE OR REPLACE VIEW analytics.v_order_performance AS
SELECT d.calendar_date, d.year, d.month, s.service_code, s.service_name,
       f.order_status, f.order_count, f.cash_order_count,
       f.cash_amount, f.cash_paid_amount, f.completed_paid_orders,
       f.eligible_fare, f.company_commission, f.driver_gross_earnings, f.refreshed_at
  FROM analytics.fact_order_daily f
  JOIN analytics.dim_date d USING (date_key)
  JOIN analytics.dim_service s USING (service_key);
