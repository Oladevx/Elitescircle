-- ============================================================
-- KingdomMentor Migration 00042: Central Notifications Engine Schema
-- Multi-channel delivery system (In-App, FCM Push, Email, SMS),
-- domain event consumer logs, FCM token registry, and delivery status tracking.
-- ============================================================

-- 1. Create notifications table
CREATE TABLE IF NOT EXISTS notifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  type TEXT NOT NULL,
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  channels TEXT[] NOT NULL DEFAULT ARRAY['in_app', 'email'],
  delivery_status TEXT NOT NULL DEFAULT 'delivered' CHECK (delivery_status IN ('pending', 'delivered', 'failed')),
  is_read BOOLEAN NOT NULL DEFAULT false,
  data JSONB DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Index
CREATE INDEX IF NOT EXISTS idx_notifications_user ON notifications(user_id, is_read, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_notifications_type ON notifications(type);

-- 2. Create fcm_tokens table
CREATE TABLE IF NOT EXISTS fcm_tokens (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  fcm_token TEXT UNIQUE NOT NULL,
  device_type TEXT NOT NULL DEFAULT 'web',
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Index
CREATE INDEX IF NOT EXISTS idx_fcm_tokens_user ON fcm_tokens(user_id);

-- Enable RLS
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE fcm_tokens ENABLE ROW LEVEL SECURITY;

-- Drop legacy policies if present
DROP POLICY IF EXISTS "notifications: user select own" ON notifications;
DROP POLICY IF EXISTS "notifications: user update own" ON notifications;
DROP POLICY IF EXISTS "fcm_tokens: user manage own" ON fcm_tokens;

-- RLS Policies
CREATE POLICY "notifications: user select own"
  ON notifications FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "notifications: user update own"
  ON notifications FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "fcm_tokens: user manage own"
  ON fcm_tokens FOR ALL USING (auth.uid() = user_id);
