-- Idempotent, additive migration for the fictional coursework Promo lifecycle.
-- Existing users, orders, and payment records are preserved.
ALTER TABLE promos ADD COLUMN IF NOT EXISTS discount_type VARCHAR(16);
ALTER TABLE promos ADD COLUMN IF NOT EXISTS discount_value NUMERIC(12,2);
ALTER TABLE promos ADD COLUMN IF NOT EXISTS minimum_order NUMERIC(12,2) NOT NULL DEFAULT 0;
ALTER TABLE promos ADD COLUMN IF NOT EXISTS usage_limit INTEGER;
ALTER TABLE promos ADD COLUMN IF NOT EXISTS service_codes TEXT[] NOT NULL DEFAULT '{}';

ALTER TABLE promo_redemptions ADD COLUMN IF NOT EXISTS status VARCHAR(16) NOT NULL DEFAULT 'CAPTURED';
ALTER TABLE promo_redemptions ADD COLUMN IF NOT EXISTS status_reason TEXT;
ALTER TABLE promo_redemptions ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW();

DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'ck_promos_discount_type') THEN
    ALTER TABLE promos ADD CONSTRAINT ck_promos_discount_type
      CHECK (discount_type IS NULL OR discount_type IN ('FIXED', 'DISCOUNT', 'PERCENT'));
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'ck_promos_discount_value') THEN
    ALTER TABLE promos ADD CONSTRAINT ck_promos_discount_value
      CHECK (discount_value IS NULL OR discount_value > 0);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'ck_promos_minimum_order') THEN
    ALTER TABLE promos ADD CONSTRAINT ck_promos_minimum_order CHECK (minimum_order >= 0);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'ck_promos_usage_limit') THEN
    ALTER TABLE promos ADD CONSTRAINT ck_promos_usage_limit
      CHECK (usage_limit IS NULL OR usage_limit >= 0);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'ck_promo_redemptions_status') THEN
    ALTER TABLE promo_redemptions ADD CONSTRAINT ck_promo_redemptions_status
      CHECK (status IN ('RESERVED', 'CAPTURED', 'RELEASED', 'REVERSED'));
  END IF;
END $$;

CREATE INDEX IF NOT EXISTS idx_order_search_expiry
  ON orders (updated_at, id)
  WHERE driver_id IS NULL AND status IN ('CREATED', 'READY_FOR_PICKUP');
CREATE INDEX IF NOT EXISTS idx_order_offers_expiry
  ON order_offers (offered_at, id) WHERE status = 'OFFERED';
