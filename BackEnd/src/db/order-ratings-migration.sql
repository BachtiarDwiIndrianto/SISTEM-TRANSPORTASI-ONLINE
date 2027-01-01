BEGIN;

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

COMMIT;
