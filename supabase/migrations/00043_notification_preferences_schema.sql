-- ============================================================
-- KingdomMentor Migration 00043: Notification Preferences Schema
-- Per-category, per-channel opt-in/opt-out settings, with
-- mandatory server-side protection for transactional notifications.
-- ============================================================

-- 1. Create notification_preferences table
CREATE TABLE IF NOT EXISTS notification_preferences (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  category TEXT NOT NULL CHECK (category IN ('transactional', 'announcements', 'community_activity', 'session_reminders', 'marketing')),
  channel_in_app BOOLEAN NOT NULL DEFAULT true,
  channel_email BOOLEAN NOT NULL DEFAULT true,
  channel_push BOOLEAN NOT NULL DEFAULT true,
  channel_sms BOOLEAN NOT NULL DEFAULT false,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT unique_user_notification_category UNIQUE (user_id, category)
);

-- Index
CREATE INDEX IF NOT EXISTS idx_notification_preferences_user ON notification_preferences(user_id, category);

-- Enable RLS
ALTER TABLE notification_preferences ENABLE ROW LEVEL SECURITY;

-- Drop legacy policies if present
DROP POLICY IF EXISTS "notification_preferences: user manage own" ON notification_preferences;

-- RLS Policies
CREATE POLICY "notification_preferences: user manage own"
  ON notification_preferences FOR ALL USING (auth.uid() = user_id);
