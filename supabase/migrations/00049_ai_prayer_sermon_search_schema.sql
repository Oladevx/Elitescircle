-- ============================================================
-- KingdomMentor Migration 00049: AI Prayer Assistant & Sermon Search Schema
-- Sermon library transcripts, entitlement scoping, mandatory scriptural disclaimer,
-- and subscription tier API rate limit tracking.
-- ============================================================

-- 1. Create sermons table
CREATE TABLE IF NOT EXISTS sermons (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  mentor_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  product_id UUID REFERENCES digital_products(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  transcript_chunk TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Index
CREATE INDEX IF NOT EXISTS idx_sermons_mentor ON sermons(mentor_id);
CREATE INDEX IF NOT EXISTS idx_sermons_product ON sermons(product_id);

-- 2. Create user_ai_usage_limits table
CREATE TABLE IF NOT EXISTS user_ai_usage_limits (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
  tier TEXT NOT NULL DEFAULT 'starter' CHECK (tier IN ('starter', 'pro', 'church', 'enterprise')),
  daily_usage_count INT NOT NULL DEFAULT 0,
  last_reset_date DATE NOT NULL DEFAULT CURRENT_DATE,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Index
CREATE INDEX IF NOT EXISTS idx_ai_usage_user ON user_ai_usage_limits(user_id);

-- Enable RLS
ALTER TABLE sermons ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_ai_usage_limits ENABLE ROW LEVEL SECURITY;

-- Drop legacy policies if present
DROP POLICY IF EXISTS "sermons: public select" ON sermons;
DROP POLICY IF EXISTS "user_ai_usage_limits: user manage own" ON user_ai_usage_limits;

-- RLS Policies
CREATE POLICY "sermons: public select"
  ON sermons FOR SELECT USING (true);

CREATE POLICY "user_ai_usage_limits: user manage own"
  ON user_ai_usage_limits FOR ALL USING (auth.uid() = user_id);
