-- Additive webhook ledger for Midtrans delivery and reconciliation.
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
ALTER TABLE payment_provider_events ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE payment_provider_events FROM PUBLIC;
