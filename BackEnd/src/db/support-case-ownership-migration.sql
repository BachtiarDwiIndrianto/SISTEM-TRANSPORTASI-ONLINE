ALTER TABLE complaints
  ADD COLUMN IF NOT EXISTS assigned_admin_id BIGINT NULL REFERENCES users(id) ON DELETE SET NULL;

ALTER TABLE sos_events
  ADD COLUMN IF NOT EXISTS assigned_admin_id BIGINT NULL REFERENCES users(id) ON DELETE SET NULL;

CREATE INDEX IF NOT EXISTS idx_complaints_assigned_admin
  ON complaints (assigned_admin_id, status, updated_at DESC);

CREATE INDEX IF NOT EXISTS idx_sos_assigned_admin
  ON sos_events (assigned_admin_id, status, updated_at DESC);
