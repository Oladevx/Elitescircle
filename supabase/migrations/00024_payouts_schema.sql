-- ============================================================
-- KingdomMentor Migration 00024: Payouts & Mentor Split Engine
-- Adds stored fee fields to payments, payouts table, and balance ledger function.
-- ============================================================

-- Add stored platform fee and mentor split columns to payments
ALTER TABLE payments 
  ADD COLUMN IF NOT EXISTS platform_fee_cents INT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS mentor_amount_cents INT NOT NULL DEFAULT 0;

-- Backfill mentor_amount_cents for existing payments (90% mentor split, 10% platform fee)
UPDATE payments 
SET platform_fee_cents = ROUND(amount_cents * 0.10),
    mentor_amount_cents = amount_cents - ROUND(amount_cents * 0.10)
WHERE mentor_amount_cents = 0 AND amount_cents > 0;

-- Create payouts table
CREATE TABLE IF NOT EXISTS payouts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  mentor_id UUID NOT NULL REFERENCES mentor_profiles(user_id) ON DELETE CASCADE,
  amount_cents INT NOT NULL CHECK (amount_cents > 0),
  currency TEXT NOT NULL DEFAULT 'USD',
  status TEXT NOT NULL DEFAULT 'paid' CHECK (status IN ('pending', 'processing', 'paid', 'failed')),
  payout_method TEXT NOT NULL DEFAULT 'manual',
  reference_id TEXT,
  processed_by UUID REFERENCES users(id) ON DELETE SET NULL,
  metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_payouts_mentor ON payouts(mentor_id);
CREATE INDEX IF NOT EXISTS idx_payouts_status ON payouts(status);

-- Enable RLS
ALTER TABLE payouts ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if any
DROP POLICY IF EXISTS "payouts: mentor read own" ON payouts;
DROP POLICY IF EXISTS "payouts: admin full access" ON payouts;

-- RLS Policy: Mentors can read their own payout history
CREATE POLICY "payouts: mentor read own"
  ON payouts FOR SELECT
  USING (auth.uid() = mentor_id);

-- RLS Policy: Admins have full access
CREATE POLICY "payouts: admin full access"
  ON payouts FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM users u
      WHERE u.id = auth.uid() AND u.role_primary = 'admin'
    )
  );

-- Database function to calculate a mentor's payable balance
CREATE OR REPLACE FUNCTION get_mentor_payable_balance(p_mentor_id UUID)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_gross_cents BIGINT := 0;
  v_fees_cents BIGINT := 0;
  v_mentor_earned_cents BIGINT := 0;
  v_payouts_paid_cents BIGINT := 0;
  v_net_balance_cents BIGINT := 0;
BEGIN
  -- Sum succeeded payments for programs owned by this mentor
  SELECT 
    COALESCE(SUM(p.amount_cents), 0),
    COALESCE(SUM(p.platform_fee_cents), 0),
    COALESCE(SUM(p.mentor_amount_cents), 0)
  INTO v_gross_cents, v_fees_cents, v_mentor_earned_cents
  FROM payments p
  JOIN programs pr ON pr.id = p.program_id
  WHERE pr.mentor_id = p_mentor_id AND p.status = 'succeeded';

  -- Sum already paid/processing payouts for this mentor
  SELECT COALESCE(SUM(amount_cents), 0)
  INTO v_payouts_paid_cents
  FROM payouts
  WHERE mentor_id = p_mentor_id AND status IN ('paid', 'processing');

  v_net_balance_cents := v_mentor_earned_cents - v_payouts_paid_cents;
  IF v_net_balance_cents < 0 THEN
    v_net_balance_cents := 0;
  END IF;

  RETURN jsonb_build_object(
    'mentorId', p_mentor_id,
    'grossCents', v_gross_cents,
    'feesCents', v_fees_cents,
    'mentorEarnedCents', v_mentor_earned_cents,
    'payoutsPaidCents', v_payouts_paid_cents,
    'netBalanceCents', v_net_balance_cents
  );
END;
$$;
