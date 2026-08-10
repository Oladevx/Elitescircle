-- ====================================================================
-- ELITESCIRCLE - MASTER DATABASE SCHEMA (CLEAN RESET & REBUILD)
-- Paste this entire file into Supabase Dashboard -> SQL Editor and click RUN.
-- ====================================================================

-- 0. CLEAN RESET (Drops legacy tables with outdated column structures like user_id)
DROP VIEW IF EXISTS public.v_prayer_room_requests CASCADE;
DROP TABLE IF EXISTS public.ai_conversation_messages CASCADE;
DROP TABLE IF EXISTS public.ai_conversation_threads CASCADE;
DROP TABLE IF EXISTS public.sermon_transcripts CASCADE;
DROP TABLE IF EXISTS public.fcm_device_tokens CASCADE;
DROP TABLE IF EXISTS public.user_notification_preferences CASCADE;
DROP TABLE IF EXISTS public.notifications CASCADE;
DROP TABLE IF EXISTS public.event_tickets CASCADE;
DROP TABLE IF EXISTS public.event_ticket_tiers CASCADE;
DROP TABLE IF EXISTS public.elites_events CASCADE;
DROP TABLE IF EXISTS public.kingdom_events CASCADE;
DROP TABLE IF EXISTS public.product_download_logs CASCADE;
DROP TABLE IF EXISTS public.product_purchases CASCADE;
DROP TABLE IF EXISTS public.digital_products CASCADE;
DROP TABLE IF EXISTS public.prayer_agreement_clicks CASCADE;
DROP TABLE IF EXISTS public.prayer_room_responses CASCADE;
DROP TABLE IF EXISTS public.prayer_room_requests CASCADE;
DROP TABLE IF EXISTS public.live_sessions CASCADE;
DROP TABLE IF EXISTS public.consultation_bookings CASCADE;
DROP TABLE IF EXISTS public.mentor_availability_schedules CASCADE;
DROP TABLE IF EXISTS public.certificates CASCADE;
DROP TABLE IF EXISTS public.quiz_submissions CASCADE;
DROP TABLE IF EXISTS public.quiz_questions CASCADE;
DROP TABLE IF EXISTS public.quizzes CASCADE;
DROP TABLE IF EXISTS public.lesson_progress CASCADE;
DROP TABLE IF EXISTS public.curriculum_lessons CASCADE;
DROP TABLE IF EXISTS public.curriculum_modules CASCADE;
DROP TABLE IF EXISTS public.community_comments CASCADE;
DROP TABLE IF EXISTS public.community_posts CASCADE;
DROP TABLE IF EXISTS public.payment_transactions CASCADE;
DROP TABLE IF EXISTS public.cohort_announcements CASCADE;
DROP TABLE IF EXISTS public.mentorship_enrollments CASCADE;
DROP TABLE IF EXISTS public.mentorship_programs CASCADE;
DROP TABLE IF EXISTS public.mentor_verification_applications CASCADE;
DROP TABLE IF EXISTS public.mentor_profiles CASCADE;
DROP TABLE IF EXISTS public.student_profiles CASCADE;
DROP TABLE IF EXISTS public.profiles CASCADE;
DROP TABLE IF EXISTS public.users CASCADE;
DROP TABLE IF EXISTS public.mentor_subscriptions CASCADE;
-- Drop legacy custom ENUM types
DROP TYPE IF EXISTS public.user_role CASCADE;
DROP TYPE IF EXISTS public.mentor_title CASCADE;
DROP TYPE IF EXISTS public.verification_status CASCADE;
DROP TYPE IF EXISTS public.program_type CASCADE;
DROP TYPE IF EXISTS public.program_status CASCADE;
DROP TYPE IF EXISTS public.enrollment_status CASCADE;
DROP TYPE IF EXISTS public.payment_gateway CASCADE;
DROP TYPE IF EXISTS public.payment_status CASCADE;
DROP TYPE IF EXISTS public.post_type CASCADE;
DROP TYPE IF EXISTS public.report_status CASCADE;
DROP TYPE IF EXISTS public.content_type CASCADE;
DROP TYPE IF EXISTS public.drip_type CASCADE;
DROP TYPE IF EXISTS public.submission_status CASCADE;
DROP TYPE IF EXISTS public.certificate_status CASCADE;
DROP TYPE IF EXISTS public.booking_status CASCADE;
DROP TYPE IF EXISTS public.live_session_type CASCADE;
DROP TYPE IF EXISTS public.live_session_status CASCADE;
DROP TYPE IF EXISTS public.prayer_category CASCADE;
DROP TYPE IF EXISTS public.prayer_visibility CASCADE;
DROP TYPE IF EXISTS public.request_kind CASCADE;
DROP TYPE IF EXISTS public.product_type CASCADE;
DROP TYPE IF EXISTS public.product_purchase_status CASCADE;
DROP TYPE IF EXISTS public.event_format CASCADE;
DROP TYPE IF EXISTS public.ticket_status CASCADE;
DROP TYPE IF EXISTS public.notification_channel CASCADE;
DROP TYPE IF EXISTS public.notification_type CASCADE;
DROP TYPE IF EXISTS public.user_account_status CASCADE;


-- 1. EXTENSIONS
CREATE EXTENSION IF NOT EXISTS vector;

-- 2. CUSTOM ENUMS
CREATE TYPE public.user_role AS ENUM ('student', 'mentor', 'admin');
CREATE TYPE public.mentor_title AS ENUM ('pastor', 'apostle', 'prophet', 'evangelist', 'teacher', 'bishop', 'elder', 'deacon', 'ministry_leader');
CREATE TYPE public.verification_status AS ENUM ('unverified', 'pending', 'verified', 'rejected');
CREATE TYPE public.program_type AS ENUM ('cohort_based', 'self_paced', 'one_on_one');
CREATE TYPE public.program_status AS ENUM ('draft', 'published', 'in_progress', 'completed', 'archived');
CREATE TYPE public.enrollment_status AS ENUM ('active', 'completed', 'dropped');
CREATE TYPE public.payment_gateway AS ENUM ('paystack', 'flutterwave', 'stripe');
CREATE TYPE public.payment_status AS ENUM ('pending', 'succeeded', 'failed', 'refunded');
CREATE TYPE public.post_type AS ENUM ('discussion', 'prayer_request', 'announcement', 'testimony');
CREATE TYPE public.report_status AS ENUM ('pending', 'resolved', 'dismissed');
CREATE TYPE public.content_type AS ENUM ('video', 'audio', 'pdf', 'slides', 'quiz', 'assignment');
CREATE TYPE public.drip_type AS ENUM ('all_at_once', 'drip_weekly', 'drip_calendar_date');
CREATE TYPE public.submission_status AS ENUM ('submitted', 'graded', 'resubmission_required');
CREATE TYPE public.certificate_status AS ENUM ('issued', 'revoked');
CREATE TYPE public.booking_status AS ENUM ('held', 'confirmed', 'cancelled', 'rescheduled', 'completed');
CREATE TYPE public.live_session_type AS ENUM ('cohort_class', 'one_on_one_consultation');
CREATE TYPE public.live_session_status AS ENUM ('scheduled', 'live', 'ended', 'cancelled');
CREATE TYPE public.prayer_category AS ENUM ('healing', 'deliverance', 'family', 'financial', 'calling_destiny', 'salvation', 'general');
CREATE TYPE public.prayer_visibility AS ENUM ('public_room', 'mentor_only', 'anonymous_public');
CREATE TYPE public.request_kind AS ENUM ('prayer_request', 'praise_report');
CREATE TYPE public.product_type AS ENUM ('ebook_pdf', 'audio_mp3', 'workbook_pdf', 'gated_link', 'resource_bundle');
CREATE TYPE public.product_purchase_status AS ENUM ('pending', 'completed', 'refunded');
CREATE TYPE public.event_format AS ENUM ('virtual', 'in_person', 'hybrid');
CREATE TYPE public.ticket_status AS ENUM ('valid', 'used', 'cancelled');
CREATE TYPE public.notification_channel AS ENUM ('in_app', 'fcm_push', 'email', 'sms');
CREATE TYPE public.notification_type AS ENUM ('live_class_starting', 'cohort_announcement', 'booking_reminder', 'payment_receipt', 'prayer_response', 'certificate_earned', 'system_alert');
CREATE TYPE public.user_account_status AS ENUM ('active', 'suspended', 'banned');

-- 3. CORE TABLES

-- Profiles Table
CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email TEXT NOT NULL,
  full_name TEXT NOT NULL,
  avatar_url TEXT NULL,
  bio TEXT NULL,
  active_role public.user_role NOT NULL DEFAULT 'student',
  account_status public.user_account_status NOT NULL DEFAULT 'active',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Student Profiles Table
CREATE TABLE IF NOT EXISTS public.student_profiles (
  id UUID PRIMARY KEY REFERENCES public.profiles(id) ON DELETE CASCADE,
  spiritual_goals TEXT NULL,
  church_affiliation TEXT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Mentor Profiles Table
CREATE TABLE IF NOT EXISTS public.mentor_profiles (
  id UUID PRIMARY KEY REFERENCES public.profiles(id) ON DELETE CASCADE,
  primary_title public.mentor_title NOT NULL DEFAULT 'ministry_leader',
  verification_status public.verification_status NOT NULL DEFAULT 'unverified',
  years_in_ministry INTEGER NOT NULL DEFAULT 0,
  ordination_doc_url TEXT NULL,
  id_proof_url TEXT NULL,
  social_links JSONB NULL DEFAULT '{}'::jsonb,
  rejection_reason TEXT NULL,
  verified_at TIMESTAMPTZ NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Mentor Verification Applications Queue
CREATE TABLE IF NOT EXISTS public.mentor_verification_applications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  mentor_id UUID NOT NULL REFERENCES public.mentor_profiles(id) ON DELETE CASCADE,
  submitted_title public.mentor_title NOT NULL,
  ordination_doc_url TEXT NOT NULL,
  id_proof_url TEXT NOT NULL,
  status public.verification_status NOT NULL DEFAULT 'pending',
  admin_notes TEXT NULL,
  reviewed_by UUID REFERENCES public.profiles(id),
  reviewed_at TIMESTAMPTZ NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Mentorship Programs Table
CREATE TABLE IF NOT EXISTS public.mentorship_programs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  mentor_id UUID NOT NULL REFERENCES public.mentor_profiles(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  cover_image_url TEXT NULL,
  program_type public.program_type NOT NULL DEFAULT 'cohort_based',
  status public.program_status NOT NULL DEFAULT 'draft',
  price NUMERIC(10,2) NOT NULL DEFAULT 0.00,
  max_capacity INTEGER NOT NULL DEFAULT 50,
  current_enrollment INTEGER NOT NULL DEFAULT 0,
  duration_weeks INTEGER NOT NULL DEFAULT 4,
  start_date TIMESTAMPTZ NULL,
  end_date TIMESTAMPTZ NULL,
  is_published BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Mentorship Enrollments Table
CREATE TABLE IF NOT EXISTS public.mentorship_enrollments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  program_id UUID NOT NULL REFERENCES public.mentorship_programs(id) ON DELETE CASCADE,
  student_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  status public.enrollment_status NOT NULL DEFAULT 'active',
  enrolled_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  completed_at TIMESTAMPTZ NULL,
  CONSTRAINT unique_student_program_enrollment UNIQUE (program_id, student_id)
);

-- Cohort Announcements Table
CREATE TABLE IF NOT EXISTS public.cohort_announcements (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  program_id UUID NOT NULL REFERENCES public.mentorship_programs(id) ON DELETE CASCADE,
  mentor_id UUID NOT NULL REFERENCES public.mentor_profiles(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  content TEXT NOT NULL,
  is_pinned BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Payment Transactions Table
CREATE TABLE IF NOT EXISTS public.payment_transactions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  program_id UUID NULL REFERENCES public.mentorship_programs(id) ON DELETE SET NULL,
  payment_gateway public.payment_gateway NOT NULL,
  gateway_tx_id TEXT NOT NULL UNIQUE,
  amount NUMERIC(10,2) NOT NULL,
  currency TEXT NOT NULL DEFAULT 'USD',
  platform_fee NUMERIC(10,2) NOT NULL, -- 10% Platform fee
  net_mentor_amount NUMERIC(10,2) NOT NULL, -- 90% Mentor payout
  status public.payment_status NOT NULL DEFAULT 'pending',
  metadata JSONB NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Community Posts & Comments
CREATE TABLE IF NOT EXISTS public.community_posts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  program_id UUID NOT NULL REFERENCES public.mentorship_programs(id) ON DELETE CASCADE,
  author_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  post_type public.post_type NOT NULL DEFAULT 'discussion',
  title TEXT NOT NULL,
  content TEXT NOT NULL,
  media_urls JSONB NULL DEFAULT '[]'::jsonb,
  is_pinned BOOLEAN NOT NULL DEFAULT FALSE,
  comment_count INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.community_comments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  post_id UUID NOT NULL REFERENCES public.community_posts(id) ON DELETE CASCADE,
  author_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  content TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Curriculum Modules & Lessons
CREATE TABLE IF NOT EXISTS public.curriculum_modules (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  program_id UUID NOT NULL REFERENCES public.mentorship_programs(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  description TEXT NULL,
  order_index INTEGER NOT NULL DEFAULT 1,
  drip_type public.drip_type NOT NULL DEFAULT 'all_at_once',
  drip_delay_days INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.curriculum_lessons (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  module_id UUID NOT NULL REFERENCES public.curriculum_modules(id) ON DELETE CASCADE,
  program_id UUID NOT NULL REFERENCES public.mentorship_programs(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  content_type public.content_type NOT NULL DEFAULT 'video',
  r2_storage_key TEXT NOT NULL,
  order_index INTEGER NOT NULL DEFAULT 1,
  duration_seconds INTEGER NOT NULL DEFAULT 0,
  is_preview BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.lesson_progress (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  lesson_id UUID NOT NULL REFERENCES public.curriculum_lessons(id) ON DELETE CASCADE,
  student_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  watch_duration_seconds INTEGER NOT NULL DEFAULT 0,
  is_completed BOOLEAN NOT NULL DEFAULT FALSE,
  completed_at TIMESTAMPTZ NULL,
  CONSTRAINT unique_student_lesson_progress UNIQUE (lesson_id, student_id)
);

-- Quizzes & Quiz Submissions
CREATE TABLE IF NOT EXISTS public.quizzes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  lesson_id UUID NOT NULL REFERENCES public.curriculum_lessons(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  passing_score_percent INTEGER NOT NULL DEFAULT 70,
  max_retries INTEGER NOT NULL DEFAULT 3,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.quiz_questions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  quiz_id UUID NOT NULL REFERENCES public.quizzes(id) ON DELETE CASCADE,
  question_text TEXT NOT NULL,
  options JSONB NOT NULL,
  correct_option_id TEXT NOT NULL,
  order_index INTEGER NOT NULL DEFAULT 1
);

CREATE TABLE IF NOT EXISTS public.quiz_submissions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  quiz_id UUID NOT NULL REFERENCES public.quizzes(id) ON DELETE CASCADE,
  student_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  score_percent NUMERIC(5,2) NOT NULL,
  passed BOOLEAN NOT NULL,
  attempt_number INTEGER NOT NULL DEFAULT 1,
  submitted_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Certificates Table
CREATE TABLE IF NOT EXISTS public.certificates (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  verification_code TEXT NOT NULL UNIQUE,
  program_id UUID NOT NULL REFERENCES public.mentorship_programs(id) ON DELETE CASCADE,
  student_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  mentor_id UUID NOT NULL REFERENCES public.mentor_profiles(id) ON DELETE CASCADE,
  student_name_snapshot TEXT NOT NULL,
  program_title_snapshot TEXT NOT NULL,
  mentor_name_snapshot TEXT NOT NULL,
  mentor_title_snapshot TEXT NOT NULL,
  pdf_url TEXT NOT NULL,
  status public.certificate_status NOT NULL DEFAULT 'issued',
  issued_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT unique_student_program_cert UNIQUE (program_id, student_id)
);

-- Consultations & Availability
CREATE TABLE IF NOT EXISTS public.mentor_availability_schedules (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  mentor_id UUID NOT NULL REFERENCES public.mentor_profiles(id) ON DELETE CASCADE,
  day_of_week INTEGER NOT NULL CHECK (day_of_week BETWEEN 1 AND 7),
  start_time_utc TIME NOT NULL,
  end_time_utc TIME NOT NULL,
  slot_duration_minutes INTEGER NOT NULL DEFAULT 60,
  buffer_minutes INTEGER NOT NULL DEFAULT 15,
  consultation_fee NUMERIC(10,2) NOT NULL DEFAULT 0.00,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.consultation_bookings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  mentor_id UUID NOT NULL REFERENCES public.mentor_profiles(id) ON DELETE CASCADE,
  student_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  start_time TIMESTAMPTZ NOT NULL,
  end_time TIMESTAMPTZ NOT NULL,
  status public.booking_status NOT NULL DEFAULT 'held',
  hold_expires_at TIMESTAMPTZ NULL,
  fee_amount NUMERIC(10,2) NOT NULL DEFAULT 0.00,
  payment_tx_id UUID REFERENCES public.payment_transactions(id) ON DELETE SET NULL,
  meeting_link TEXT NULL,
  student_notes TEXT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Live Sessions (Jitsi)
CREATE TABLE IF NOT EXISTS public.live_sessions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  program_id UUID NULL REFERENCES public.mentorship_programs(id) ON DELETE CASCADE,
  booking_id UUID NULL REFERENCES public.consultation_bookings(id) ON DELETE CASCADE,
  host_mentor_id UUID NOT NULL REFERENCES public.mentor_profiles(id) ON DELETE CASCADE,
  session_type public.live_session_type NOT NULL,
  title TEXT NOT NULL,
  room_name TEXT NOT NULL UNIQUE,
  scheduled_start_time TIMESTAMPTZ NOT NULL,
  status public.live_session_status NOT NULL DEFAULT 'scheduled',
  started_at TIMESTAMPTZ NULL,
  ended_at TIMESTAMPTZ NULL,
  fallback_meeting_url TEXT NULL,
  recording_r2_key TEXT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Prayer Room
CREATE TABLE IF NOT EXISTS public.prayer_room_requests (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  author_id UUID NULL REFERENCES public.profiles(id) ON DELETE SET NULL,
  is_anonymous BOOLEAN NOT NULL DEFAULT FALSE,
  target_mentor_id UUID NULL REFERENCES public.mentor_profiles(id) ON DELETE SET NULL,
  request_kind public.request_kind NOT NULL DEFAULT 'prayer_request',
  category public.prayer_category NOT NULL DEFAULT 'general',
  visibility public.prayer_visibility NOT NULL DEFAULT 'public_room',
  title TEXT NOT NULL,
  content TEXT NOT NULL,
  intercessor_count INTEGER NOT NULL DEFAULT 0,
  is_answered BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.prayer_room_responses (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  request_id UUID NOT NULL REFERENCES public.prayer_room_requests(id) ON DELETE CASCADE,
  mentor_id UUID NOT NULL REFERENCES public.mentor_profiles(id) ON DELETE CASCADE,
  scripture_reference TEXT NULL,
  prayer_content TEXT NOT NULL,
  is_private_to_requester BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.prayer_agreement_clicks (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  request_id UUID NOT NULL REFERENCES public.prayer_room_requests(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT unique_user_request_agreement UNIQUE (request_id, user_id)
);

-- Digital Store
CREATE TABLE IF NOT EXISTS public.digital_products (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  mentor_id UUID NOT NULL REFERENCES public.mentor_profiles(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  product_type public.product_type NOT NULL DEFAULT 'ebook_pdf',
  price NUMERIC(10,2) NOT NULL DEFAULT 0.00,
  cover_image_url TEXT NULL,
  r2_file_key TEXT NOT NULL,
  file_size_bytes BIGINT NOT NULL DEFAULT 0,
  is_published BOOLEAN NOT NULL DEFAULT TRUE,
  sales_count INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.product_purchases (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  product_id UUID NOT NULL REFERENCES public.digital_products(id) ON DELETE CASCADE,
  buyer_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  payment_tx_id UUID REFERENCES public.payment_transactions(id) ON DELETE SET NULL,
  amount_paid NUMERIC(10,2) NOT NULL,
  status public.product_purchase_status NOT NULL DEFAULT 'completed',
  download_count INTEGER NOT NULL DEFAULT 0,
  max_downloads_allowed INTEGER NOT NULL DEFAULT 3,
  purchased_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT unique_buyer_product_purchase UNIQUE (product_id, buyer_id)
);

CREATE TABLE IF NOT EXISTS public.product_download_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  purchase_id UUID NOT NULL REFERENCES public.product_purchases(id) ON DELETE CASCADE,
  downloaded_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Events & Ticketing
CREATE TABLE IF NOT EXISTS public.elites_events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  host_mentor_id UUID NOT NULL REFERENCES public.mentor_profiles(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  event_format public.event_format NOT NULL DEFAULT 'virtual',
  venue_name TEXT NULL,
  venue_address TEXT NULL,
  virtual_stream_url TEXT NULL,
  start_time TIMESTAMPTZ NOT NULL,
  end_time TIMESTAMPTZ NOT NULL,
  is_published BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.event_ticket_tiers (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  event_id UUID NOT NULL REFERENCES public.elites_events(id) ON DELETE CASCADE,
  tier_name TEXT NOT NULL,
  price NUMERIC(10,2) NOT NULL DEFAULT 0.00,
  capacity INTEGER NOT NULL,
  tickets_sold INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS public.event_tickets (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  event_id UUID NOT NULL REFERENCES public.elites_events(id) ON DELETE CASCADE,
  tier_id UUID NOT NULL REFERENCES public.event_ticket_tiers(id) ON DELETE CASCADE,
  attendee_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  payment_tx_id UUID REFERENCES public.payment_transactions(id) ON DELETE SET NULL,
  qr_code_token TEXT NOT NULL UNIQUE,
  status public.ticket_status NOT NULL DEFAULT 'valid',
  checked_in_at TIMESTAMPTZ NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT unique_attendee_event_tier UNIQUE (tier_id, attendee_id)
);

-- Notifications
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

CREATE TABLE IF NOT EXISTS public.fcm_device_tokens (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  device_token TEXT NOT NULL UNIQUE,
  platform TEXT NOT NULL DEFAULT 'web',
  last_used_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- AI Sermon Transcripts & Vectors
CREATE TABLE IF NOT EXISTS public.sermon_transcripts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  program_id UUID NULL REFERENCES public.mentorship_programs(id) ON DELETE CASCADE,
  lesson_id UUID NULL REFERENCES public.curriculum_lessons(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  transcript_text TEXT NOT NULL,
  embedding vector(1536) NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.ai_conversation_threads (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  feature_context TEXT NOT NULL DEFAULT 'disciple_assistant',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.ai_conversation_messages (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  thread_id UUID NOT NULL REFERENCES public.ai_conversation_threads(id) ON DELETE CASCADE,
  sender_role TEXT NOT NULL CHECK (sender_role IN ('user', 'assistant')),
  content TEXT NOT NULL,
  scripture_citations JSONB NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 4. DB VIEWS
CREATE OR REPLACE VIEW public.v_prayer_room_requests AS
SELECT 
  id,
  CASE WHEN is_anonymous THEN NULL ELSE author_id END AS author_id,
  is_anonymous,
  target_mentor_id,
  request_kind,
  category,
  visibility,
  title,
  content,
  intercessor_count,
  is_answered,
  created_at
FROM public.prayer_room_requests;

-- 5. RLS SECURITY POLICIES

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.student_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mentor_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mentorship_programs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mentorship_enrollments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.certificates ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.consultation_bookings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.live_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.prayer_room_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.digital_products ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.product_purchases ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.elites_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.event_tickets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Public profiles are viewable by everyone" ON public.profiles FOR SELECT USING (true);
CREATE POLICY "Users can update own profile" ON public.profiles FOR UPDATE USING (auth.uid() = id);

CREATE POLICY "Public can view active published programs" ON public.mentorship_programs FOR SELECT USING (is_published = true OR auth.uid() = mentor_id);
CREATE POLICY "Mentors manage own programs" ON public.mentorship_programs FOR ALL USING (auth.uid() = mentor_id);

CREATE POLICY "Students view own enrollments" ON public.mentorship_enrollments FOR SELECT USING (auth.uid() = student_id OR EXISTS (SELECT 1 FROM public.mentorship_programs WHERE id = program_id AND mentor_id = auth.uid()));

CREATE POLICY "Public view valid certificates" ON public.certificates FOR SELECT USING (true);

-- 6. SECURITY DEFINER RPC FUNCTIONS

-- Helper function: Is Admin
CREATE OR REPLACE FUNCTION public.is_admin(p_user_id UUID)
RETURNS BOOLEAN LANGUAGE plpgsql SECURITY DEFINER AS $$
BEGIN
  RETURN EXISTS (SELECT 1 FROM public.profiles WHERE id = p_user_id AND active_role = 'admin');
END;
$$;

-- Helper function: Is Enrolled
CREATE OR REPLACE FUNCTION public.is_enrolled(p_user_id UUID, p_program_id UUID)
RETURNS BOOLEAN LANGUAGE plpgsql SECURITY DEFINER AS $$
BEGIN
  RETURN EXISTS (SELECT 1 FROM public.mentorship_enrollments WHERE student_id = p_user_id AND program_id = p_program_id AND status = 'active');
END;
$$;

-- Atomic Enrollment RPC (Select For Update)
CREATE OR REPLACE FUNCTION public.enroll_in_program(p_program_id UUID, p_payment_tx_id UUID DEFAULT NULL)
RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER AS $$
DECLARE
  v_student_id UUID := auth.uid();
  v_program public.mentorship_programs%ROWTYPE;
  v_enrollment_id UUID;
BEGIN
  IF v_student_id IS NULL THEN RAISE EXCEPTION 'Not authenticated'; END IF;

  SELECT * INTO v_program FROM public.mentorship_programs WHERE id = p_program_id FOR UPDATE;

  IF v_program.id IS NULL THEN RETURN jsonb_build_object('success', false, 'error', 'Program not found'); END IF;
  IF v_program.current_enrollment >= v_program.max_capacity THEN RETURN jsonb_build_object('success', false, 'error', 'Cohort capacity is FULL'); END IF;

  INSERT INTO public.mentorship_enrollments (program_id, student_id, status)
  VALUES (p_program_id, v_student_id, 'active')
  ON CONFLICT (program_id, student_id) DO UPDATE SET status = 'active'
  RETURNING id INTO v_enrollment_id;

  UPDATE public.mentorship_programs SET current_enrollment = current_enrollment + 1 WHERE id = p_program_id;

  RETURN jsonb_build_object('success', true, 'enrollment_id', v_enrollment_id);
END;
$$;

-- Auto-Issue Certificate RPC
CREATE OR REPLACE FUNCTION public.check_and_issue_certificate(p_program_id UUID)
RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER AS $$
DECLARE
  v_student_id UUID := auth.uid();
  v_total_lessons INT := 0;
  v_completed_lessons INT := 0;
  v_program public.mentorship_programs%ROWTYPE;
  v_mentor_prof public.profiles%ROWTYPE;
  v_mentor_det public.mentor_profiles%ROWTYPE;
  v_student_prof public.profiles%ROWTYPE;
  v_code TEXT;
  v_cert_id UUID;
  v_pdf TEXT;
BEGIN
  IF v_student_id IS NULL THEN RAISE EXCEPTION 'Not authenticated'; END IF;

  SELECT COUNT(*) INTO v_total_lessons FROM public.curriculum_lessons WHERE program_id = p_program_id;
  IF v_total_lessons = 0 THEN RETURN jsonb_build_object('issued', false, 'reason', 'No lessons in program'); END IF;

  SELECT COUNT(DISTINCT lp.lesson_id) INTO v_completed_lessons
  FROM public.lesson_progress lp JOIN public.curriculum_lessons cl ON cl.id = lp.lesson_id
  WHERE cl.program_id = p_program_id AND lp.student_id = v_student_id AND lp.is_completed = true;

  IF v_completed_lessons < v_total_lessons THEN
    RETURN jsonb_build_object('issued', false, 'reason', format('Incomplete: %s of %s completed', v_completed_lessons, v_total_lessons));
  END IF;

  SELECT * INTO v_program FROM public.mentorship_programs WHERE id = p_program_id;
  SELECT * INTO v_mentor_prof FROM public.profiles WHERE id = v_program.mentor_id;
  SELECT * INTO v_mentor_det FROM public.mentor_profiles WHERE id = v_program.mentor_id;
  SELECT * INTO v_student_prof FROM public.profiles WHERE id = v_student_id;

  v_code := 'EC-' || TO_CHAR(NOW(), 'YYYY') || '-' || UPPER(SUBSTRING(MD5(RANDOM()::text || NOW()::text) FROM 1 FOR 6));
  v_pdf := 'https://storage.elitescircle.org/certificates/' || v_code || '.pdf';

  INSERT INTO public.certificates (
    verification_code, program_id, student_id, mentor_id,
    student_name_snapshot, program_title_snapshot, mentor_name_snapshot, mentor_title_snapshot, pdf_url
  )
  VALUES (
    v_code, p_program_id, v_student_id, v_program.mentor_id,
    v_student_prof.full_name, v_program.title, v_mentor_prof.full_name, v_mentor_det.primary_title::text, v_pdf
  )
  ON CONFLICT (program_id, student_id) DO UPDATE SET status = 'issued'
  RETURNING id INTO v_cert_id;

  RETURN jsonb_build_object('issued', true, 'certificate_id', v_cert_id, 'verification_code', v_code, 'pdf_url', v_pdf);
END;
$$;

-- Hold Consultation Slot RPC
CREATE OR REPLACE FUNCTION public.hold_consultation_slot(p_mentor_id UUID, p_start_time TIMESTAMPTZ, p_end_time TIMESTAMPTZ, p_student_notes TEXT DEFAULT NULL)
RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER AS $$
DECLARE
  v_student_id UUID := auth.uid();
  v_fee NUMERIC(10,2) := 0.00;
  v_booking_id UUID;
  v_hold_expires TIMESTAMPTZ;
BEGIN
  IF v_student_id IS NULL THEN RAISE EXCEPTION 'Not authenticated'; END IF;

  PERFORM 1 FROM public.consultation_bookings WHERE mentor_id = p_mentor_id FOR UPDATE;

  IF EXISTS (
    SELECT 1 FROM public.consultation_bookings
    WHERE mentor_id = p_mentor_id AND (status = 'confirmed' OR (status = 'held' AND hold_expires_at > NOW()))
      AND ((start_time <= p_start_time AND end_time > p_start_time) OR (start_time < p_end_time AND end_time >= p_end_time))
  ) THEN
    RETURN jsonb_build_object('success', false, 'error', 'Slot already reserved');
  END IF;

  SELECT COALESCE(consultation_fee, 0.00) INTO v_fee FROM public.mentor_availability_schedules WHERE mentor_id = p_mentor_id AND is_active = true LIMIT 1;
  v_hold_expires := NOW() + INTERVAL '10 minutes';

  INSERT INTO public.consultation_bookings (mentor_id, student_id, start_time, end_time, status, hold_expires_at, fee_amount, student_notes)
  VALUES (p_mentor_id, v_student_id, p_start_time, p_end_time, 'held', v_hold_expires, v_fee, p_student_notes)
  RETURNING id INTO v_booking_id;

  RETURN jsonb_build_object('success', true, 'booking_id', v_booking_id, 'fee_amount', v_fee, 'hold_expires_at', v_hold_expires);
END;
$$;

-- Live Session Access Gate RPC
CREATE OR REPLACE FUNCTION public.get_live_session_access(p_session_id UUID)
RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER AS $$
DECLARE
  v_user_id UUID := auth.uid();
  v_session public.live_sessions%ROWTYPE;
  v_is_auth BOOLEAN := false;
BEGIN
  IF v_user_id IS NULL THEN RETURN jsonb_build_object('authorized', false, 'error', 'Not authenticated'); END IF;

  SELECT * INTO v_session FROM public.live_sessions WHERE id = p_session_id;
  IF v_session.id IS NULL THEN RETURN jsonb_build_object('authorized', false, 'error', 'Session not found'); END IF;

  IF v_user_id = v_session.host_mentor_id OR public.is_admin(v_user_id) THEN v_is_auth := true;
  ELSIF v_session.program_id IS NOT NULL AND public.is_enrolled(v_user_id, v_session.program_id) THEN v_is_auth := true;
  ELSIF v_session.booking_id IS NOT NULL AND EXISTS (SELECT 1 FROM public.consultation_bookings WHERE id = v_session.booking_id AND student_id = v_user_id) THEN v_is_auth := true;
  END IF;

  IF NOT v_is_auth THEN RETURN jsonb_build_object('authorized', false, 'error', 'Access Denied: Not enrolled in cohort'); END IF;

  RETURN jsonb_build_object(
    'authorized', true, 'session_id', v_session.id, 'room_name', v_session.room_name,
    'title', v_session.title, 'status', v_session.status, 'is_host', (v_user_id = v_session.host_mentor_id),
    'fallback_meeting_url', v_session.fallback_meeting_url, 'jitsi_domain', 'meet.jit.si'
  );
END;
$$;

-- Event Ticket Purchase RPC (Atomic Capacity Lock)
CREATE OR REPLACE FUNCTION public.purchase_event_ticket(p_tier_id UUID, p_payment_tx_id UUID DEFAULT NULL)
RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER AS $$
DECLARE
  v_attendee_id UUID := auth.uid();
  v_tier public.event_ticket_tiers%ROWTYPE;
  v_qr TEXT;
  v_ticket_id UUID;
BEGIN
  IF v_attendee_id IS NULL THEN RAISE EXCEPTION 'Not authenticated'; END IF;

  SELECT * INTO v_tier FROM public.event_ticket_tiers WHERE id = p_tier_id FOR UPDATE;
  IF v_tier.id IS NULL THEN RETURN jsonb_build_object('success', false, 'error', 'Tier not found'); END IF;
  IF v_tier.tickets_sold >= v_tier.capacity THEN RETURN jsonb_build_object('success', false, 'error', 'Tier is SOLD OUT'); END IF;

  v_qr := 'TKT-' || TO_CHAR(NOW(), 'YYYY') || '-' || UPPER(SUBSTRING(MD5(RANDOM()::text || NOW()::text) FROM 1 FOR 6));

  INSERT INTO public.event_tickets (event_id, tier_id, attendee_id, payment_tx_id, qr_code_token, status)
  VALUES (v_tier.event_id, p_tier_id, v_attendee_id, p_payment_tx_id, v_qr, 'valid')
  ON CONFLICT (tier_id, attendee_id) DO UPDATE SET status = 'valid'
  RETURNING id INTO v_ticket_id;

  UPDATE public.event_ticket_tiers SET tickets_sold = tickets_sold + 1 WHERE id = p_tier_id;

  RETURN jsonb_build_object('success', true, 'ticket_id', v_ticket_id, 'qr_code_token', v_qr, 'tier_name', v_tier.tier_name);
END;
$$;

-- Validate & Check-in Ticket Pass RPC (Staff Scanner)
CREATE OR REPLACE FUNCTION public.validate_and_checkin_ticket(p_qr_code TEXT)
RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER AS $$
DECLARE
  v_scanner_id UUID := auth.uid();
  v_ticket public.event_tickets%ROWTYPE;
  v_event public.elites_events%ROWTYPE;
  v_attendee public.profiles%ROWTYPE;
BEGIN
  IF v_scanner_id IS NULL THEN RETURN jsonb_build_object('valid', false, 'error', 'Not authenticated'); END IF;

  SELECT * INTO v_ticket FROM public.event_tickets WHERE qr_code_token = p_qr_code;
  IF v_ticket.id IS NULL THEN RETURN jsonb_build_object('valid', false, 'error', 'Invalid Ticket Pass'); END IF;
  IF v_ticket.status = 'used' THEN RETURN jsonb_build_object('valid', false, 'error', format('ALREADY CHECKED IN at %s', TO_CHAR(v_ticket.checked_in_at, 'HH12:MI AM'))); END IF;

  SELECT * INTO v_event FROM public.elites_events WHERE id = v_ticket.event_id;
  SELECT * INTO v_attendee FROM public.profiles WHERE id = v_ticket.attendee_id;

  UPDATE public.event_tickets SET status = 'used', checked_in_at = NOW() WHERE id = v_ticket.id;

  RETURN jsonb_build_object('valid', true, 'ticket_id', v_ticket.id, 'attendee_name', v_attendee.full_name, 'event_title', v_event.title);
END;
$$;

-- Public contact form submissions are written by the NestJS service-role client.
CREATE TABLE IF NOT EXISTS public.contact_inquiries (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL CHECK (char_length(name) BETWEEN 1 AND 120),
  email TEXT NOT NULL CHECK (char_length(email) BETWEEN 3 AND 160),
  message TEXT NOT NULL DEFAULT '' CHECK (char_length(message) <= 2000),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_contact_inquiries_created_at
  ON public.contact_inquiries(created_at DESC);

ALTER TABLE public.contact_inquiries ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "contact inquiries: service role insert"
  ON public.contact_inquiries;

CREATE POLICY "contact inquiries: service role insert"
  ON public.contact_inquiries
  FOR INSERT TO service_role
  WITH CHECK (true);

-- Mentor subscription tracking (Starter is free; Premium/Pro are paid)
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

-- Admin Platform Analytics RPC
CREATE OR REPLACE FUNCTION public.get_admin_platform_analytics()
RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER AS $$
DECLARE
  v_users INT := 0; v_mentors INT := 0; v_cohorts INT := 0;
  v_gross NUMERIC(12,2) := 0.00; v_fee NUMERIC(12,2) := 0.00; v_reserve NUMERIC(12,2) := 0.00;
BEGIN
  IF NOT public.is_admin(auth.uid()) THEN RAISE EXCEPTION 'Access denied: Admin required'; END IF;

  SELECT COUNT(*) INTO v_users FROM public.profiles;
  SELECT COUNT(*) INTO v_mentors FROM public.mentor_profiles WHERE verification_status = 'verified';
  SELECT COUNT(*) INTO v_cohorts FROM public.mentorship_programs WHERE is_published = true;

  SELECT COALESCE(SUM(amount), 0.00), COALESCE(SUM(platform_fee), 0.00), COALESCE(SUM(net_mentor_amount), 0.00)
  INTO v_gross, v_fee, v_reserve FROM public.payment_transactions WHERE status = 'succeeded';

  RETURN jsonb_build_object(
    'total_registered_users', v_users, 'total_verified_mentors', v_mentors,
    'total_active_cohorts', v_cohorts, 'total_gross_revenue', v_gross,
    'total_platform_fee_retained', v_fee, 'total_mentor_payouts_reserved', v_reserve
  );
END;
$$;

-- pgvector Cosine Similarity Match RPC
CREATE OR REPLACE FUNCTION public.match_sermon_transcripts(
  query_embedding vector(1536),
  match_threshold FLOAT DEFAULT 0.5,
  match_count INT DEFAULT 5
)
RETURNS TABLE (id UUID, program_id UUID, title TEXT, transcript_text TEXT, similarity FLOAT)
LANGUAGE plpgsql SECURITY DEFINER AS $$
BEGIN
  RETURN QUERY
  SELECT st.id, st.program_id, st.title, st.transcript_text, 1 - (st.embedding <=> query_embedding) AS similarity
  FROM public.sermon_transcripts st
  WHERE st.embedding IS NOT NULL AND 1 - (st.embedding <=> query_embedding) > match_threshold
  ORDER BY st.embedding <=> query_embedding
  LIMIT match_count;
END;
$$;
