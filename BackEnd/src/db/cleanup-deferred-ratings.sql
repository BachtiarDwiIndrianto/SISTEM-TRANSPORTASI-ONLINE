-- Q-ODR-009 keeps rating inactive and excludes rating schema from the approved MVP.
-- Verified before cleanup: every row in these tables belonged to the fictional coursework seed batch.
BEGIN;
DO $$
DECLARE
  has_nonfictional_driver_rows BOOLEAN := FALSE;
  has_nonfictional_merchant_rows BOOLEAN := FALSE;
BEGIN
  IF to_regclass('public.driver_ratings') IS NOT NULL THEN
    EXECUTE 'SELECT EXISTS (SELECT 1 FROM driver_ratings r JOIN orders o ON o.id=r.order_id WHERE o.idempotency_key NOT LIKE ''coursework-fictitious-v1:order:%'')'
      INTO has_nonfictional_driver_rows;
  END IF;
  IF to_regclass('public.merchant_ratings') IS NOT NULL THEN
    EXECUTE 'SELECT EXISTS (SELECT 1 FROM merchant_ratings r JOIN orders o ON o.id=r.order_id WHERE o.idempotency_key NOT LIKE ''coursework-fictitious-v1:order:%'')'
      INTO has_nonfictional_merchant_rows;
  END IF;
  IF has_nonfictional_driver_rows OR has_nonfictional_merchant_rows THEN
    RAISE EXCEPTION 'Refusing to remove rating rows outside the verified fictional batch';
  END IF;
END $$;
DROP TABLE IF EXISTS merchant_ratings;
DROP TABLE IF EXISTS driver_ratings;
COMMIT;
