-- ====================================================================
-- KINGDOMMENTOR - PHASE 3: PAYMENTS & PLATFORM FEE MIGRATION SQL
-- ====================================================================

-- 1. CUSTOM ENUMS
CREATE TYPE public.payment_provider AS ENUM ('stripe', 'flutterwave', 'paystack');
CREATE TYPE public.payment_status AS ENUM ('pending', 'succeeded', 'failed', 'refunded', 'requires_action');
CREATE TYPE public.payout_status AS ENUM ('pending', 'processing', 'completed', 'failed');

-- 2. TABLES

-- Payment Transactions Table
CREATE TABLE IF NOT EXISTS public.payment_transactions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  program_id UUID NOT NULL REFERENCES public.mentorship_programs(id) ON DELETE CASCADE,
  provider public.payment_provider NOT NULL,
  provider_tx_id TEXT NOT NULL UNIQUE,
  amount NUMERIC(10,2) NOT NULL,
  currency TEXT NOT NULL DEFAULT 'USD',
  platform_fee_amount NUMERIC(10,2) NOT NULL DEFAULT 0.00,
  mentor_amount NUMERIC(10,2) NOT NULL DEFAULT 0.00,
  status public.payment_status NOT NULL DEFAULT 'pending',
  idempotency_key TEXT NOT NULL UNIQUE,
  metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Mentor Payouts Table
CREATE TABLE IF NOT EXISTS public.mentor_payouts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  mentor_id UUID NOT NULL REFERENCES public.mentor_profiles(id) ON DELETE CASCADE,
  amount NUMERIC(10,2) NOT NULL,
  currency TEXT NOT NULL DEFAULT 'USD',
  status public.payout_status NOT NULL DEFAULT 'pending',
  bank_details JSONB NOT NULL DEFAULT '{}'::jsonb,
  payout_ref TEXT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  processed_at TIMESTAMPTZ NULL
);

-- Webhook Event Logs Table (Idempotency Guard)
CREATE TABLE IF NOT EXISTS public.webhook_event_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  provider public.payment_provider NOT NULL,
  event_id TEXT NOT NULL UNIQUE,
  event_type TEXT NOT NULL,
  payload JSONB NOT NULL,
  processed BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. RLS POLICIES

ALTER TABLE public.payment_transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mentor_payouts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.webhook_event_logs ENABLE ROW LEVEL SECURITY;

-- Transactions Policies
CREATE POLICY "Users can view their own payment transactions"
  ON public.payment_transactions FOR SELECT
  USING (
    auth.uid() = user_id OR
    EXISTS (SELECT 1 FROM public.mentorship_programs WHERE id = program_id AND mentor_id = auth.uid()) OR
    public.is_admin(auth.uid())
  );

-- Direct client INSERT/UPDATE forbidden for payment_transactions
CREATE POLICY "Service Role controls payment inserts"
  ON public.payment_transactions FOR INSERT
  WITH CHECK (false);

-- Mentor Payouts Policies
CREATE POLICY "Mentors can view their own payouts"
  ON public.mentor_payouts FOR SELECT
  USING (auth.uid() = mentor_id OR public.is_admin(auth.uid()));

CREATE POLICY "No direct client insert on payouts"
  ON public.mentor_payouts FOR INSERT
  WITH CHECK (false);

-- Webhook logs accessible to admins only
CREATE POLICY "Admins can view webhook logs"
  ON public.webhook_event_logs FOR SELECT
  USING (public.is_admin(auth.uid()));

-- 4. RPC FOR MENTOR EARNINGS SUMMARY
CREATE OR REPLACE FUNCTION public.get_mentor_earnings_summary(p_mentor_id UUID)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_caller UUID := auth.uid();
  v_total_revenue NUMERIC(10,2) := 0.00;
  v_total_platform_fee NUMERIC(10,2) := 0.00;
  v_net_mentor_earnings NUMERIC(10,2) := 0.00;
  v_pending_payout NUMERIC(10,2) := 0.00;
BEGIN
  IF v_caller IS NULL OR (v_caller != p_mentor_id AND NOT public.is_admin(v_caller)) THEN
    RAISE EXCEPTION 'Unauthorized';
  END IF;

  SELECT 
    COALESCE(SUM(amount), 0.00),
    COALESCE(SUM(platform_fee_amount), 0.00),
    COALESCE(SUM(mentor_amount), 0.00)
  INTO v_total_revenue, v_total_platform_fee, v_net_mentor_earnings
  FROM public.payment_transactions pt
  JOIN public.mentorship_programs mp ON mp.id = pt.program_id
  WHERE mp.mentor_id = p_mentor_id AND pt.status = 'succeeded';

  SELECT COALESCE(SUM(amount), 0.00)
  INTO v_pending_payout
  FROM public.mentor_payouts
  WHERE mentor_id = p_mentor_id AND status = 'pending';

  RETURN jsonb_build_object(
    'total_revenue', v_total_revenue,
    'platform_fee', v_total_platform_fee,
    'net_earnings', v_net_mentor_earnings,
    'pending_payout', v_pending_payout,
    'available_for_payout', GREATEST(0.00, v_net_mentor_earnings - v_pending_payout)
  );
END;
$$;

-- 5. INDEXES
CREATE INDEX IF NOT EXISTS idx_payments_user ON public.payment_transactions (user_id);
CREATE INDEX IF NOT EXISTS idx_payments_program ON public.payment_transactions (program_id);
CREATE INDEX IF NOT EXISTS idx_payments_status ON public.payment_transactions (status);
CREATE INDEX IF NOT EXISTS idx_payouts_mentor ON public.mentor_payouts (mentor_id);
