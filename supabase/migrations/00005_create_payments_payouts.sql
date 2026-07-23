-- ============================================================
-- KingdomMentor Migration 00005: Payments and Payouts
-- Handles transactions, idempotency, platform fees, and mentor payouts.
-- ============================================================

CREATE TABLE payments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
  provider payment_provider NOT NULL,
  provider_ref TEXT NOT NULL,
  amount_cents INT NOT NULL,
  currency TEXT NOT NULL DEFAULT 'USD',
  platform_fee_cents INT NOT NULL DEFAULT 0,
  status payment_status NOT NULL DEFAULT 'pending',
  idempotency_key UUID UNIQUE NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Link payment_id in enrollments table
ALTER TABLE enrollments
  ADD CONSTRAINT fk_enrollments_payment
  FOREIGN KEY (payment_id) REFERENCES payments(id) ON DELETE SET NULL;

CREATE TABLE payouts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  mentor_id UUID NOT NULL REFERENCES mentor_profiles(user_id) ON DELETE RESTRICT,
  amount_cents INT NOT NULL,
  status payout_status NOT NULL DEFAULT 'pending',
  paid_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
