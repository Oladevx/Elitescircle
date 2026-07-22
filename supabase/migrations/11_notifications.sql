-- ====================================================================
-- KINGDOMMENTOR - PHASE 11: NOTIFICATIONS MIGRATION SQL
-- ====================================================================

-- 1. CUSTOM ENUMS
CREATE TYPE public.notification_channel AS ENUM ('in_app', 'fcm_push', 'email', 'sms');
CREATE TYPE public.notification_type AS ENUM (
  'live_class_starting', 
  'cohort_announcement', 
  'booking_reminder', 
  'payment_receipt', 
  'prayer_response', 
  'certificate_earned',
  'system_alert'
);

-- 2. TABLES

-- In-App Notifications Table
CREATE TABLE IF NOT EXISTS public.notifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  type public.notification_type NOT NULL,
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  deep_link_route TEXT NULL,
  is_read BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- User Notification Preferences Table
CREATE TABLE IF NOT EXISTS public.user_notification_preferences (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE UNIQUE,
  push_enabled BOOLEAN NOT NULL DEFAULT TRUE,
  email_enabled BOOLEAN NOT NULL DEFAULT TRUE,
  sms_enabled BOOLEAN NOT NULL DEFAULT FALSE,
  notify_live_sessions BOOLEAN NOT NULL DEFAULT TRUE,
  notify_announcements BOOLEAN NOT NULL DEFAULT TRUE,
  notify_bookings BOOLEAN NOT NULL DEFAULT TRUE,
  notify_prayer_responses BOOLEAN NOT NULL DEFAULT TRUE,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- FCM Device Tokens Table
CREATE TABLE IF NOT EXISTS public.fcm_device_tokens (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  device_token TEXT NOT NULL UNIQUE,
  platform TEXT NOT NULL DEFAULT 'web',
  last_used_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. RLS POLICIES

ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_notification_preferences ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.fcm_device_tokens ENABLE ROW LEVEL SECURITY;

-- Notifications Policies
CREATE POLICY "Users can view and update their notifications"
  ON public.notifications FOR ALL
  USING (auth.uid() = user_id OR public.is_admin(auth.uid()));

-- Preferences Policies
CREATE POLICY "Users can manage their notification preferences"
  ON public.user_notification_preferences FOR ALL
  USING (auth.uid() = user_id OR public.is_admin(auth.uid()));

-- FCM Tokens Policies
CREATE POLICY "Users can manage their FCM device tokens"
  ON public.fcm_device_tokens FOR ALL
  USING (auth.uid() = user_id OR public.is_admin(auth.uid()));

-- 4. SECURITY DEFINER RPCs

-- RPC 1: Create In-App Notification
CREATE OR REPLACE FUNCTION public.create_in_app_notification(
  p_user_id UUID,
  p_type public.notification_type,
  p_title TEXT,
  p_body TEXT,
  p_deep_link TEXT DEFAULT NULL
)
RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_notification_id UUID;
BEGIN
  INSERT INTO public.notifications (
    user_id, type, title, body, deep_link_route
  )
  VALUES (
    p_user_id, p_type, p_title, p_body, p_deep_link
  )
  RETURNING id INTO v_notification_id;

  RETURN v_notification_id;
END;
$$;

-- RPC 2: Mark All Notifications Read
CREATE OR REPLACE FUNCTION public.mark_notifications_read()
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  UPDATE public.notifications
  SET is_read = true
  WHERE user_id = auth.uid() AND is_read = false;
END;
$$;

-- 5. INDEXES
CREATE INDEX IF NOT EXISTS idx_notifications_user ON public.notifications (user_id);
CREATE INDEX IF NOT EXISTS idx_notifications_read ON public.notifications (user_id, is_read);
