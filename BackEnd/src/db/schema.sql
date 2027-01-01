-- OJEK ONLINE runtime schema (PostgreSQL 15+).
-- Only tables needed by the implemented flows are created here.
-- Deferred entities (activity_flags, manager_reports,
-- service_pricing_versions) are intentionally absent.
-- No tariff, commission, promo value, emergency number, or provider credential is seeded.

-- ---------------------------------------------------------------------------
-- Trigger function: auto-update updated_at on every row change
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$;

-- ---------------------------------------------------------------------------
-- users
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS users (
  id               BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  public_id        UUID          NOT NULL DEFAULT gen_random_uuid(),
  name             VARCHAR(120)  NOT NULL,
  phone            VARCHAR(32)   NULL,
  email            VARCHAR(191)  NULL,
  gender           CHAR(1)       NULL,
  phone_verified_at   TIMESTAMPTZ NULL,
  email_verified_at   TIMESTAMPTZ NULL,
  password_hash    VARCHAR(255)  NOT NULL,
  role             VARCHAR(16)   NOT NULL,
  account_status   VARCHAR(24)   NOT NULL DEFAULT 'PENDING_OTP',
  created_at       TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
  updated_at       TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
  CONSTRAINT uq_users_public_id UNIQUE (public_id),
  CONSTRAINT uq_users_phone     UNIQUE (phone),
  CONSTRAINT uq_users_email     UNIQUE (email)
);

DO $$ BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_trigger
    WHERE tgname = 'trg_users_updated_at'
      AND tgrelid = 'users'::regclass
  ) THEN
    CREATE TRIGGER trg_users_updated_at
      BEFORE UPDATE ON users
      FOR EACH ROW EXECUTE FUNCTION set_updated_at();
  END IF;
END $$;

-- ---------------------------------------------------------------------------
-- otp_challenges
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS otp_challenges (
  id             UUID          NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  identifier     VARCHAR(191)  NOT NULL,
  channel        VARCHAR(16)   NOT NULL,
  purpose        VARCHAR(32)   NOT NULL,
  code_hash      VARCHAR(255)  NOT NULL,
  expires_at     TIMESTAMPTZ   NOT NULL,
  attempts       INT           NOT NULL DEFAULT 0,
  max_attempts   INT           NOT NULL DEFAULT 5,
  consumed_at    TIMESTAMPTZ   NULL,
  superseded_at  TIMESTAMPTZ   NULL,
  created_at     TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_otp_identifier ON otp_challenges (identifier, purpose);

-- ---------------------------------------------------------------------------
-- user_sessions
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS user_sessions (
  id                    UUID          NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id               BIGINT        NOT NULL,
  client_type           VARCHAR(24)   NOT NULL,
  refresh_token_hash    VARCHAR(255)  NOT NULL,
  refresh_token_lookup  CHAR(64)      NOT NULL,
  expires_at            TIMESTAMPTZ   NOT NULL,
  revoked_at            TIMESTAMPTZ   NULL,
  created_at            TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_sessions_user ON user_sessions (user_id);

-- ---------------------------------------------------------------------------
-- services
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS services (
  id                          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  code                        VARCHAR(16)  NOT NULL,
  name                        VARCHAR(64)  NOT NULL,
  is_available_for_new_orders BOOLEAN      NOT NULL DEFAULT FALSE,
  created_at                  TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
  CONSTRAINT uq_services_code UNIQUE (code)
);

-- ---------------------------------------------------------------------------
-- promos
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS promos (
  id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  code       VARCHAR(40)   NOT NULL,
  title      VARCHAR(160)  NOT NULL,
  terms      TEXT          NOT NULL,
  starts_at  TIMESTAMPTZ   NULL,
  ends_at    TIMESTAMPTZ   NULL,
  is_active  BOOLEAN       NOT NULL DEFAULT FALSE,
  discount_type VARCHAR(16) NULL CHECK (discount_type IN ('FIXED', 'DISCOUNT', 'PERCENT')),
  discount_value NUMERIC(12,2) NULL CHECK (discount_value > 0),
  minimum_order NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (minimum_order >= 0),
  usage_limit INTEGER NULL CHECK (usage_limit IS NULL OR usage_limit >= 0),
  service_codes TEXT[] NOT NULL DEFAULT '{}',
  created_at TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
  CONSTRAINT uq_promos_code UNIQUE (code)
);

-- ---------------------------------------------------------------------------
-- orders
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS orders (
  id               BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  public_id        VARCHAR(40)   NOT NULL,
  customer_id      BIGINT        NOT NULL,
  driver_id        BIGINT        NULL,
  service_code     VARCHAR(16)   NOT NULL,
  pickup_lat       DECIMAL(10,7) NULL,
  pickup_lng       DECIMAL(10,7) NULL,
  dropoff_lat      DECIMAL(10,7) NULL,
  dropoff_lng      DECIMAL(10,7) NULL,
  status           VARCHAR(32)   NOT NULL DEFAULT 'CREATED',
  version          INT           NOT NULL DEFAULT 1,
  payment_status   VARCHAR(32)   NOT NULL DEFAULT 'PENDING',
  fare_snapshot    JSONB         NULL,
  service_details  JSONB         NULL,
  note             TEXT          NULL,
  idempotency_key  VARCHAR(191)  NOT NULL,
  created_at       TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
  updated_at       TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
  CONSTRAINT uq_orders_public_id   UNIQUE (public_id),
  CONSTRAINT uq_orders_idempotency UNIQUE (idempotency_key)
);

CREATE INDEX IF NOT EXISTS idx_orders_customer ON orders (customer_id, created_at);
CREATE INDEX IF NOT EXISTS idx_orders_status   ON orders (status);

ALTER TABLE orders ADD COLUMN IF NOT EXISTS service_details JSONB NULL;

DO $$ BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_trigger
    WHERE tgname = 'trg_orders_updated_at'
      AND tgrelid = 'orders'::regclass
  ) THEN
    CREATE TRIGGER trg_orders_updated_at
      BEFORE UPDATE ON orders
      FOR EACH ROW EXECUTE FUNCTION set_updated_at();
  END IF;
END $$;

-- ---------------------------------------------------------------------------
-- order_status_history
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS order_status_history (
  id           BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  order_id     BIGINT       NOT NULL,
  from_status  VARCHAR(32)  NULL,
  to_status    VARCHAR(32)  NOT NULL,
  actor_role   VARCHAR(16)  NULL,
  note         VARCHAR(255) NULL,
  created_at   TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_order_history_order ON order_status_history (order_id, created_at);

-- ---------------------------------------------------------------------------
-- order_ratings
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS order_ratings (
  id             BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  order_id       BIGINT       NOT NULL REFERENCES orders (id) ON DELETE CASCADE,
  rater_user_id  BIGINT       NOT NULL REFERENCES users (id),
  rated_user_id  BIGINT       NOT NULL REFERENCES users (id),
  rating         SMALLINT     NOT NULL CHECK (rating BETWEEN 1 AND 5),
  created_at     TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
  updated_at     TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
  CONSTRAINT uq_order_ratings_rater UNIQUE (order_id, rater_user_id),
  CONSTRAINT ck_order_ratings_distinct_users CHECK (rater_user_id <> rated_user_id)
);

CREATE INDEX IF NOT EXISTS idx_order_ratings_subject ON order_ratings (rated_user_id, created_at);

DO $$ BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_trigger
    WHERE tgname = 'trg_order_ratings_updated_at'
      AND tgrelid = 'order_ratings'::regclass
  ) THEN
    CREATE TRIGGER trg_order_ratings_updated_at
      BEFORE UPDATE ON order_ratings
      FOR EACH ROW EXECUTE FUNCTION set_updated_at();
  END IF;
END $$;

-- ---------------------------------------------------------------------------
-- payments
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS payments (
  id           BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  order_id     BIGINT        NOT NULL,
  method       VARCHAR(24)   NOT NULL,
  payment_type VARCHAR(32)   NULL,
  status       VARCHAR(24)   NOT NULL DEFAULT 'PENDING',
  amount       DECIMAL(12,2) NULL,
  provider_order_id VARCHAR(80) NULL,
  payment_url  TEXT          NULL,
  confirmed_at TIMESTAMPTZ   NULL,
  created_at   TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
  CONSTRAINT uq_payments_order UNIQUE (order_id)
);

ALTER TABLE payments ADD COLUMN IF NOT EXISTS provider_order_id VARCHAR(80) NULL;
ALTER TABLE payments ADD COLUMN IF NOT EXISTS payment_url TEXT NULL;
ALTER TABLE payments ADD COLUMN IF NOT EXISTS payment_type VARCHAR(32) NULL;
CREATE UNIQUE INDEX IF NOT EXISTS uq_payments_provider_order_id
  ON payments (provider_order_id) WHERE provider_order_id IS NOT NULL;

CREATE TABLE IF NOT EXISTS payment_attempts (
  id                BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  order_id          BIGINT        NOT NULL REFERENCES orders (id),
  attempt_number    INT           NOT NULL,
  provider_order_id VARCHAR(100)  NOT NULL,
  status            VARCHAR(24)   NOT NULL DEFAULT 'CREATING',
  payment_type      VARCHAR(32)   NULL,
  payment_url       TEXT          NULL,
  expires_at        TIMESTAMPTZ   NOT NULL,
  created_at        TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
  confirmed_at      TIMESTAMPTZ   NULL,
  CONSTRAINT uq_payment_attempt_order_number UNIQUE (order_id, attempt_number),
  CONSTRAINT uq_payment_attempt_provider_order UNIQUE (provider_order_id)
);

CREATE INDEX IF NOT EXISTS idx_payment_attempts_order_created
  ON payment_attempts (order_id, attempt_number DESC);

CREATE TABLE IF NOT EXISTS payment_provider_events (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  provider VARCHAR(24) NOT NULL,
  event_key VARCHAR(160) NOT NULL,
  provider_order_id VARCHAR(100) NOT NULL,
  transaction_status VARCHAR(32) NOT NULL,
  status_code VARCHAR(8) NOT NULL,
  gross_amount DECIMAL(12,2) NOT NULL,
  payment_type VARCHAR(32),
  payload JSONB NOT NULL,
  processing_status VARCHAR(16) NOT NULL DEFAULT 'RECEIVED'
    CHECK (processing_status IN ('RECEIVED', 'APPLIED', 'REPLAYED', 'REJECTED')),
  received_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  processed_at TIMESTAMPTZ,
  CONSTRAINT uq_payment_provider_event UNIQUE (provider, event_key)
);
CREATE INDEX IF NOT EXISTS idx_payment_provider_events_reconcile
  ON payment_provider_events (processing_status, received_at);

-- ---------------------------------------------------------------------------
-- drivers
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS drivers (
  id                   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id              BIGINT      NOT NULL,
  verification_status  VARCHAR(24) NOT NULL DEFAULT 'PENDING',
  availability_status  VARCHAR(16) NOT NULL DEFAULT 'OFFLINE',
  created_at           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT uq_drivers_user UNIQUE (user_id)
);

-- ---------------------------------------------------------------------------
-- vehicles
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS vehicles (
  id            BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  driver_id     BIGINT        NOT NULL,
  vehicle_type  VARCHAR(32)   NOT NULL,
  brand_model   VARCHAR(120)  NULL,
  plate_number  VARCHAR(32)   NOT NULL,
  stnk_number   VARCHAR(64)   NULL,
  is_primary    BOOLEAN       NOT NULL DEFAULT FALSE,
  created_at    TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_vehicles_driver ON vehicles (driver_id);

-- ---------------------------------------------------------------------------
-- driver_documents
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS driver_documents (
  id             BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  driver_id      BIGINT       NOT NULL,
  document_type  VARCHAR(16)  NOT NULL,
  status         VARCHAR(24)  NOT NULL DEFAULT 'PENDING',
  storage_ref    VARCHAR(255) NULL,
  review_note    TEXT         NULL,
  created_at     TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
  CONSTRAINT uq_documents_driver_type UNIQUE (driver_id, document_type)
);

-- ---------------------------------------------------------------------------
-- order_offers
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS order_offers (
  id            BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  order_id      BIGINT      NOT NULL,
  driver_id     BIGINT      NOT NULL,
  status        VARCHAR(24) NOT NULL DEFAULT 'OFFERED',
  offered_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  responded_at  TIMESTAMPTZ NULL,
  CONSTRAINT uq_offer_order_driver UNIQUE (order_id, driver_id)
);

-- ---------------------------------------------------------------------------
-- driver_locations
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS driver_locations (
  id           BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  driver_id    BIGINT        NOT NULL,
  order_id     BIGINT        NULL REFERENCES orders(id) ON DELETE CASCADE,
  latitude     DECIMAL(10,7) NOT NULL,
  longitude    DECIMAL(10,7) NOT NULL,
  accuracy     DECIMAL(8,2)  NULL,
  heading      DECIMAL(5,2)  NULL,
  recorded_at  TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_locations_driver ON driver_locations (driver_id, recorded_at);
ALTER TABLE driver_locations ADD COLUMN IF NOT EXISTS order_id BIGINT NULL REFERENCES orders(id) ON DELETE CASCADE;
CREATE INDEX IF NOT EXISTS idx_locations_order_recent ON driver_locations (order_id, recorded_at DESC) WHERE order_id IS NOT NULL;

-- ---------------------------------------------------------------------------
-- driver_earnings
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS driver_earnings (
  id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  driver_id  BIGINT        NOT NULL,
  order_id   BIGINT        NOT NULL,
  amount     DECIMAL(12,2) NULL,
  status     VARCHAR(24)   NOT NULL DEFAULT 'PENDING_RULE',
  created_at TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
  CONSTRAINT uq_earnings_order UNIQUE (order_id)
);

-- ---------------------------------------------------------------------------
-- notifications
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS notifications (
  id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id    BIGINT       NOT NULL,
  type       VARCHAR(48)  NOT NULL,
  title      VARCHAR(160) NOT NULL,
  body       VARCHAR(500) NULL,
  payload    JSONB        NULL,
  read_at    TIMESTAMPTZ  NULL,
  created_at TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_notifications_user ON notifications (user_id, created_at);

-- Device push tokens are stored as hashes; raw provider tokens are never persisted.
CREATE TABLE IF NOT EXISTS push_device_tokens (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  device_id VARCHAR(120) NOT NULL,
  token_hash CHAR(64) NOT NULL,
  token_ciphertext TEXT NULL,
  token_iv VARCHAR(32) NULL,
  token_tag VARCHAR(32) NULL,
  platform VARCHAR(16) NOT NULL,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT uq_push_user_device UNIQUE (user_id, device_id),
  CONSTRAINT uq_push_token_hash UNIQUE (token_hash),
  CONSTRAINT ck_push_platform CHECK (platform IN ('android', 'ios'))
);

CREATE INDEX IF NOT EXISTS idx_push_device_tokens_user ON push_device_tokens (user_id);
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

-- ---------------------------------------------------------------------------
-- saved_addresses
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS saved_addresses (
  id           BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id      BIGINT        NOT NULL,
  label        VARCHAR(80)   NOT NULL,
  address_line VARCHAR(255)  NOT NULL,
  latitude     DECIMAL(10,7) NULL,
  longitude    DECIMAL(10,7) NULL,
  is_favorite  BOOLEAN       NOT NULL DEFAULT FALSE,
  created_at   TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_saved_addresses_user ON saved_addresses (user_id);

-- ---------------------------------------------------------------------------
-- order_messages
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS order_messages (
  id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  order_id    BIGINT        NOT NULL,
  sender_id   BIGINT        NOT NULL,
  sender_role VARCHAR(16)   NOT NULL,
  body        VARCHAR(1000) NOT NULL,
  read_at     TIMESTAMPTZ   NULL,
  created_at  TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_order_messages_order ON order_messages (order_id, created_at);

-- ---------------------------------------------------------------------------
-- sos_events
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS sos_events (
  id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  order_id   BIGINT        NULL,
  user_id    BIGINT        NOT NULL,
  latitude   DECIMAL(10,7) NULL,
  longitude  DECIMAL(10,7) NULL,
  status     VARCHAR(24)   NOT NULL DEFAULT 'OPEN',
  created_at TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);

ALTER TABLE sos_events ADD COLUMN IF NOT EXISTS resolution_note TEXT NULL;
ALTER TABLE sos_events ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW();
ALTER TABLE sos_events ADD COLUMN IF NOT EXISTS assigned_admin_id BIGINT NULL REFERENCES users(id) ON DELETE SET NULL;

CREATE INDEX IF NOT EXISTS idx_sos_user ON sos_events (user_id, created_at);

-- ---------------------------------------------------------------------------
-- support_configs
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS support_configs (
  id           BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  config_key   VARCHAR(64)  NOT NULL,
  config_value VARCHAR(255) NULL,
  updated_at   TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
  CONSTRAINT uq_support_config_key UNIQUE (config_key)
);

DO $$ BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_trigger
    WHERE tgname = 'trg_support_configs_updated_at'
      AND tgrelid = 'support_configs'::regclass
  ) THEN
    CREATE TRIGGER trg_support_configs_updated_at
      BEFORE UPDATE ON support_configs
      FOR EACH ROW EXECUTE FUNCTION set_updated_at();
  END IF;
END $$;

-- ---------------------------------------------------------------------------
-- audit_logs
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS audit_logs (
  id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  actor_id    BIGINT      NULL,
  actor_role  VARCHAR(16) NULL,
  action      VARCHAR(80) NOT NULL,
  target_type VARCHAR(64) NULL,
  target_id   VARCHAR(64) NULL,
  metadata    JSONB       NULL,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_audit_created ON audit_logs (created_at);

-- ---------------------------------------------------------------------------
-- complaints
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS complaints (
  id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  order_id        BIGINT       NULL,
  complainant_id  BIGINT       NOT NULL,
  subject         VARCHAR(160) NOT NULL,
  body            TEXT         NOT NULL,
  status          VARCHAR(24)  NOT NULL DEFAULT 'OPEN',
  created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

ALTER TABLE complaints ADD COLUMN IF NOT EXISTS resolution_note TEXT NULL;
ALTER TABLE complaints ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW();
ALTER TABLE complaints ADD COLUMN IF NOT EXISTS assigned_admin_id BIGINT NULL REFERENCES users(id) ON DELETE SET NULL;

CREATE INDEX IF NOT EXISTS idx_complaints_status ON complaints (status);

-- ---------------------------------------------------------------------------
-- merchants  (CR-001, gated)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS merchants (
  id                       BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name                     VARCHAR(160) NOT NULL,
  latitude                 DECIMAL(10,7) NULL,
  longitude                DECIMAL(10,7) NULL,
  is_active_for_new_orders BOOLEAN      NOT NULL DEFAULT FALSE,
  created_at               TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

ALTER TABLE merchants ADD COLUMN IF NOT EXISTS latitude DECIMAL(10,7) NULL;
ALTER TABLE merchants ADD COLUMN IF NOT EXISTS longitude DECIMAL(10,7) NULL;

-- ---------------------------------------------------------------------------
-- menu_items  (CR-001, gated)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS menu_items (
  id           BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  merchant_id  BIGINT        NOT NULL,
  name         VARCHAR(160)  NOT NULL,
  price        DECIMAL(12,2) NULL,
  is_available BOOLEAN       NOT NULL DEFAULT FALSE
);

CREATE INDEX IF NOT EXISTS idx_menu_merchant ON menu_items (merchant_id);

-- ---------------------------------------------------------------------------
-- food_order_items  (CR-001, gated)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS food_order_items (
  id           BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  order_id     BIGINT NOT NULL,
  menu_item_id BIGINT NOT NULL,
  quantity     INT    NOT NULL DEFAULT 1
);

CREATE INDEX IF NOT EXISTS idx_food_items_order ON food_order_items (order_id);

-- ---------------------------------------------------------------------------
-- shipment_details  (CR-001, gated)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS shipment_details (
  id               BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  order_id         BIGINT       NOT NULL,
  recipient_name   VARCHAR(120) NULL,
  recipient_phone  VARCHAR(32)  NULL,
  item_description TEXT         NULL,
  weight_kg        DECIMAL(6,3) NULL,
  length_cm        DECIMAL(6,2) NULL,
  width_cm         DECIMAL(6,2) NULL,
  height_cm        DECIMAL(6,2) NULL,
  handover_name    VARCHAR(120) NULL,
  handover_at      TIMESTAMPTZ  NULL,
  photo_ref        VARCHAR(255) NULL,
  CONSTRAINT uq_shipment_order UNIQUE (order_id)
);

ALTER TABLE shipment_details ADD COLUMN IF NOT EXISTS recipient_phone VARCHAR(32) NULL;
ALTER TABLE shipment_details ADD COLUMN IF NOT EXISTS weight_kg DECIMAL(6,3) NULL;
ALTER TABLE shipment_details ADD COLUMN IF NOT EXISTS length_cm DECIMAL(6,2) NULL;
ALTER TABLE shipment_details ADD COLUMN IF NOT EXISTS width_cm DECIMAL(6,2) NULL;
ALTER TABLE shipment_details ADD COLUMN IF NOT EXISTS height_cm DECIMAL(6,2) NULL;
ALTER TABLE shipment_details ADD COLUMN IF NOT EXISTS handover_name VARCHAR(120) NULL;
ALTER TABLE shipment_details ADD COLUMN IF NOT EXISTS handover_at TIMESTAMPTZ NULL;

-- ---------------------------------------------------------------------------
-- promo_redemptions  (CR-001, gated)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS promo_redemptions (
  id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  promo_id   BIGINT        NOT NULL,
  order_id   BIGINT        NOT NULL,
  user_id    BIGINT        NOT NULL,
  amount     DECIMAL(12,2) NULL,
  status     VARCHAR(16) NOT NULL DEFAULT 'CAPTURED' CHECK (status IN ('RESERVED', 'CAPTURED', 'RELEASED', 'REVERSED')),
  status_reason TEXT NULL,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  created_at TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
  CONSTRAINT uq_redemption_order UNIQUE (order_id)
);

CREATE INDEX IF NOT EXISTS idx_redemption_promo ON promo_redemptions (promo_id);
CREATE INDEX IF NOT EXISTS idx_order_search_expiry
  ON orders (updated_at, id)
  WHERE driver_id IS NULL AND status IN ('CREATED', 'READY_FOR_PICKUP');
CREATE INDEX IF NOT EXISTS idx_order_offers_expiry
  ON order_offers (offered_at, id) WHERE status = 'OFFERED';
ALTER TABLE promos ADD COLUMN IF NOT EXISTS discount_type VARCHAR(16);
ALTER TABLE promos ADD COLUMN IF NOT EXISTS discount_value NUMERIC(12,2);
ALTER TABLE promos ADD COLUMN IF NOT EXISTS minimum_order NUMERIC(12,2) NOT NULL DEFAULT 0;
ALTER TABLE promos ADD COLUMN IF NOT EXISTS usage_limit INTEGER;
ALTER TABLE promos ADD COLUMN IF NOT EXISTS service_codes TEXT[] NOT NULL DEFAULT '{}';
ALTER TABLE promo_redemptions ADD COLUMN IF NOT EXISTS status VARCHAR(16) NOT NULL DEFAULT 'CAPTURED';
ALTER TABLE promo_redemptions ADD COLUMN IF NOT EXISTS status_reason TEXT;
ALTER TABLE promo_redemptions ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW();

-- ---------------------------------------------------------------------------
-- Seed: services
-- ---------------------------------------------------------------------------
INSERT INTO services (code, name, is_available_for_new_orders)
VALUES
  ('OJEK',     'Ojek',    FALSE),
  ('MOBIL',    'Mobil',   FALSE),
  ('FOOD',     'Makanan', FALSE),
  ('DELIVERY', 'Kirim',   FALSE)
ON CONFLICT (code) DO UPDATE SET name = EXCLUDED.name;
