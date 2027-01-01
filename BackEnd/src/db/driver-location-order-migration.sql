ALTER TABLE driver_locations
  ADD COLUMN IF NOT EXISTS order_id BIGINT NULL REFERENCES orders(id) ON DELETE CASCADE;

CREATE INDEX IF NOT EXISTS idx_locations_order_recent
  ON driver_locations (order_id, recorded_at DESC)
  WHERE order_id IS NOT NULL;
