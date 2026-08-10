-- ============================================================
-- ElitesCircle Migration 00055: Mentor subscription tracking
-- Tracks which mentor is on Starter (free), Premium, or Pro.
-- ============================================================

CREATE TABLE IF NOT EXISTS public.mentor_subscriptions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  mentor_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  tier TEXT NOT NULL CHECK (tier IN ('starter', 'premium', 'pro')),
  interval TEXT NOT NULL CHECK (interval IN ('monthly', 'annual')),
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'canceled', 'past_due', 'trialing')),
  current_period_start TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  current_period_end TIMESTAMPTZ NOT NULL DEFAULT NOW() + INTERVAL '30 days',
  amount_cents INT NOT NULL DEFAULT 0,
  currency TEXT NOT NULL DEFAULT 'NGN',
  paystack_plan_code TEXT,
  paystack_subscription_code TEXT,
  metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_mentor_subscriptions_mentor_id
  ON public.mentor_subscriptions(mentor_id);

CREATE INDEX IF NOT EXISTS idx_mentor_subscriptions_status_period
  ON public.mentor_subscriptions(status, current_period_end DESC);

ALTER TABLE public.mentor_subscriptions ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "mentor subscriptions: service role all" ON public.mentor_subscriptions;
CREATE POLICY "mentor subscriptions: service role all"
  ON public.mentor_subscriptions
  TO service_role
  USING (true)
  WITH CHECK (true);

DROP POLICY IF EXISTS "mentor subscriptions: own read" ON public.mentor_subscriptions;
CREATE POLICY "mentor subscriptions: own read"
  ON public.mentor_subscriptions
  FOR SELECT
  USING (mentor_id = auth.uid());
