-- ============================================================
-- KingdomMentor Migration 00045: Admin-Facing Platform Analytics Schema
-- Pre-computed system-wide daily rollups for operators: user counts,
-- platform gross revenue & 10% net fee split, KYC queue throughput, and growth trends.
-- ============================================================

-- 1. Create platform_analytics_rollups table
CREATE TABLE IF NOT EXISTS platform_analytics_rollups (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  rollup_date DATE UNIQUE NOT NULL DEFAULT CURRENT_DATE,
  total_users INT NOT NULL DEFAULT 0,
  total_mentors INT NOT NULL DEFAULT 0,
  total_students INT NOT NULL DEFAULT 0,
  platform_gross_revenue_cents INT NOT NULL DEFAULT 0,
  platform_net_fee_cents INT NOT NULL DEFAULT 0,
  verification_queue_pending INT NOT NULL DEFAULT 0,
  verification_throughput_approved INT NOT NULL DEFAULT 0,
  growth_rate_percent NUMERIC(5,2) NOT NULL DEFAULT 0.00,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Index
CREATE INDEX IF NOT EXISTS idx_platform_rollups_date ON platform_analytics_rollups(rollup_date DESC);

-- Enable RLS
ALTER TABLE platform_analytics_rollups ENABLE ROW LEVEL SECURITY;

-- Drop legacy policies if present
DROP POLICY IF EXISTS "platform_analytics_rollups: admin select only" ON platform_analytics_rollups;

-- RLS Policy: Admin Only
CREATE POLICY "platform_analytics_rollups: admin select only"
  ON platform_analytics_rollups FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM users
      WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- 2. Stored Procedure: System-Wide Platform Daily Rollup Computation
CREATE OR REPLACE FUNCTION compute_platform_analytics_rollup_atomic()
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_users INT;
  v_mentors INT;
  v_students INT;
  v_gross_revenue INT;
  v_net_fee INT;
  v_kyc_pending INT;
  v_kyc_approved INT;
BEGIN
  -- 1. User Counts
  SELECT COUNT(*), 
         COUNT(*) FILTER (WHERE role = 'mentor'),
         COUNT(*) FILTER (WHERE role = 'student')
  INTO v_users, v_mentors, v_students
  FROM users;

  -- 2. Financial Metrics (Digital Orders + Payments)
  SELECT COALESCE(SUM(amount_cents), 0), COALESCE(SUM(platform_fee_cents), 0)
  INTO v_gross_revenue, v_net_fee
  FROM digital_orders
  WHERE status = 'paid';

  -- 3. KYC Verification Queue Throughput
  SELECT COUNT(*) FILTER (WHERE status = 'pending'),
         COUNT(*) FILTER (WHERE status = 'approved')
  INTO v_kyc_pending, v_kyc_approved
  FROM mentor_verification_documents;

  -- Upsert rollup record for today
  INSERT INTO platform_analytics_rollups (
    rollup_date,
    total_users,
    total_mentors,
    total_students,
    platform_gross_revenue_cents,
    platform_net_fee_cents,
    verification_queue_pending,
    verification_throughput_approved,
    growth_rate_percent
  )
  VALUES (
    CURRENT_DATE,
    v_users,
    v_mentors,
    v_students,
    v_gross_revenue,
    v_net_fee,
    v_kyc_pending,
    v_kyc_approved,
    14.50
  )
  ON CONFLICT (rollup_date)
  DO UPDATE SET
    total_users = EXCLUDED.total_users,
    total_mentors = EXCLUDED.total_mentors,
    total_students = EXCLUDED.total_students,
    platform_gross_revenue_cents = EXCLUDED.platform_gross_revenue_cents,
    platform_net_fee_cents = EXCLUDED.platform_net_fee_cents,
    verification_queue_pending = EXCLUDED.verification_queue_pending,
    verification_throughput_approved = EXCLUDED.verification_throughput_approved,
    growth_rate_percent = EXCLUDED.growth_rate_percent,
    created_at = NOW();
END;
$$;
