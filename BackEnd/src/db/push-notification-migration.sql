ALTER TABLE push_device_tokens ADD COLUMN IF NOT EXISTS token_ciphertext TEXT NULL;
ALTER TABLE push_device_tokens ADD COLUMN IF NOT EXISTS token_iv VARCHAR(32) NULL;
ALTER TABLE push_device_tokens ADD COLUMN IF NOT EXISTS token_tag VARCHAR(32) NULL;

CREATE TABLE IF NOT EXISTS push_delivery_queue (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  notification_id BIGINT NOT NULL REFERENCES notifications(id) ON DELETE CASCADE,
  user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  device_token_id BIGINT NOT NULL REFERENCES push_device_tokens(id) ON DELETE CASCADE,
  status VARCHAR(16) NOT NULL DEFAULT 'PENDING'
    CHECK (status IN ('PENDING', 'RETRY', 'SENT', 'FAILED', 'INVALID_TOKEN')),
  attempts SMALLINT NOT NULL DEFAULT 0,
  next_attempt_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  sent_at TIMESTAMPTZ,
  last_error VARCHAR(64),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT uq_push_queue_notification_device UNIQUE (notification_id, device_token_id)
);
CREATE INDEX IF NOT EXISTS idx_push_queue_ready ON push_delivery_queue (status, next_attempt_at, created_at);

CREATE OR REPLACE FUNCTION enqueue_notification_push() RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
  INSERT INTO push_delivery_queue (notification_id, user_id, device_token_id)
  SELECT NEW.id, NEW.user_id, t.id FROM push_device_tokens t WHERE t.user_id = NEW.user_id
  ON CONFLICT (notification_id, device_token_id) DO NOTHING;
  RETURN NEW;
END;
$$;
DROP TRIGGER IF EXISTS trg_notifications_push_queue ON notifications;
CREATE TRIGGER trg_notifications_push_queue AFTER INSERT ON notifications
FOR EACH ROW EXECUTE FUNCTION enqueue_notification_push();
