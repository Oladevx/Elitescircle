-- Synchronize ElitesCircle live Supabase schema, views, triggers, RPCs, and RLS policies
-- with all Flutter Web application queries across Mentor, Student, and Admin portals.

ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS user_id UUID;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS display_name TEXT;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS role TEXT DEFAULT 'student';
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS slug TEXT;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS is_suspended BOOLEAN NOT NULL DEFAULT false;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS timezone TEXT DEFAULT 'UTC';

CREATE OR REPLACE VIEW public.users AS SELECT * FROM public.profiles;

ALTER TABLE public.mentor_profiles ADD COLUMN IF NOT EXISTS user_id UUID;
ALTER TABLE public.mentor_profiles ADD COLUMN IF NOT EXISTS ministry_name TEXT DEFAULT 'Kingdom Discipleship Ministry';
ALTER TABLE public.mentor_profiles ADD COLUMN IF NOT EXISTS testimonies JSONB DEFAULT '[]'::jsonb;
ALTER TABLE public.mentor_profiles ADD COLUMN IF NOT EXISTS bio TEXT;
ALTER TABLE public.mentor_profiles ADD COLUMN IF NOT EXISTS display_name TEXT;
ALTER TABLE public.mentor_profiles ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ DEFAULT NOW();

ALTER TABLE public.programs ADD COLUMN IF NOT EXISTS status TEXT NOT NULL DEFAULT 'published';
ALTER TABLE public.programs ADD COLUMN IF NOT EXISTS type TEXT NOT NULL DEFAULT 'cohort';
ALTER TABLE public.programs ADD COLUMN IF NOT EXISTS enrolled_count INT NOT NULL DEFAULT 0;
ALTER TABLE public.programs ADD COLUMN IF NOT EXISTS mentor_name TEXT DEFAULT 'Emmanuel Stephen';
ALTER TABLE public.programs ADD COLUMN IF NOT EXISTS meeting_schedule TEXT DEFAULT 'Saturdays · 6:00 PM WAT (Live Audio)';
ALTER TABLE public.programs ADD COLUMN IF NOT EXISTS slug TEXT;
ALTER TABLE public.programs ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW();

ALTER TABLE public.enrollments ADD COLUMN IF NOT EXISTS status TEXT NOT NULL DEFAULT 'active';
ALTER TABLE public.enrollments ADD COLUMN IF NOT EXISTS progress_percent INT NOT NULL DEFAULT 0;
ALTER TABLE public.enrollments ADD COLUMN IF NOT EXISTS cohort_id UUID;
ALTER TABLE public.enrollments ADD COLUMN IF NOT EXISTS created_at TIMESTAMPTZ NOT NULL DEFAULT NOW();
ALTER TABLE public.enrollments ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW();

CREATE TABLE IF NOT EXISTS public.cohort_schedules (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  program_id UUID REFERENCES public.programs(id) ON DELETE CASCADE,
  mentor_id UUID,
  name TEXT NOT NULL DEFAULT 'Cohort 1',
  start_date TIMESTAMPTZ DEFAULT NOW(),
  end_date TIMESTAMPTZ,
  meeting_days TEXT DEFAULT 'Saturdays · 6:00 PM WAT',
  meeting_time TEXT DEFAULT '6:00 PM WAT',
  timezone TEXT DEFAULT 'Africa/Lagos',
  max_students INT DEFAULT 30,
  enrolled_count INT DEFAULT 0,
  status TEXT DEFAULT 'upcoming',
  weekly_slots JSONB DEFAULT '[]'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE OR REPLACE VIEW public.cohorts AS SELECT * FROM public.cohort_schedules;

ALTER TABLE public.live_sessions ADD COLUMN IF NOT EXISTS host_id UUID;
ALTER TABLE public.live_sessions ADD COLUMN IF NOT EXISTS mentorship_id UUID;
ALTER TABLE public.live_sessions ADD COLUMN IF NOT EXISTS server_url TEXT NOT NULL DEFAULT 'https://meet.jit.si';
ALTER TABLE public.live_sessions ADD COLUMN IF NOT EXISTS scheduled_at TIMESTAMPTZ NOT NULL DEFAULT NOW();
ALTER TABLE public.live_sessions ADD COLUMN IF NOT EXISTS override_url TEXT;

ALTER TABLE public.certificates ADD COLUMN IF NOT EXISTS verify_code TEXT;
ALTER TABLE public.certificates ADD COLUMN IF NOT EXISTS program_title TEXT;
ALTER TABLE public.certificates ADD COLUMN IF NOT EXISTS student_name TEXT;
ALTER TABLE public.certificates ADD COLUMN IF NOT EXISTS mentor_name TEXT;
ALTER TABLE public.certificates ADD COLUMN IF NOT EXISTS created_at TIMESTAMPTZ NOT NULL DEFAULT NOW();

ALTER TABLE public.prayer_requests ADD COLUMN IF NOT EXISTS title TEXT NOT NULL DEFAULT 'Prayer Request';
ALTER TABLE public.prayer_responses ADD COLUMN IF NOT EXISTS request_id UUID;

CREATE OR REPLACE VIEW public.v_public_prayer_requests AS
SELECT
  pr.id,
  pr.title,
  pr.body,
  pr.is_anonymous,
  pr.status::text AS status,
  pr.created_at,
  CASE
    WHEN pr.is_anonymous THEN 'Anonymous Believer'
    ELSE COALESCE(
      (SELECT p.display_name FROM public.profiles p WHERE p.id = pr.author_id LIMIT 1),
      'Kingdom Believer'
    )
  END AS author_display_name,
  (
    SELECT count(*)::int
    FROM public.prayer_responses r
    WHERE r.prayer_request_id = pr.id OR r.request_id = pr.id
  ) AS response_count
FROM public.prayer_requests pr;

ALTER TABLE public.discussions ADD COLUMN IF NOT EXISTS author_name TEXT NOT NULL DEFAULT 'Believer';
ALTER TABLE public.discussions ADD COLUMN IF NOT EXISTS author_avatar TEXT;
ALTER TABLE public.discussions ADD COLUMN IF NOT EXISTS type TEXT NOT NULL DEFAULT 'discussion';
ALTER TABLE public.discussions ADD COLUMN IF NOT EXISTS comment_count INT NOT NULL DEFAULT 0;

ALTER TABLE public.comments ADD COLUMN IF NOT EXISTS author_name TEXT NOT NULL DEFAULT 'Believer';
ALTER TABLE public.comments ADD COLUMN IF NOT EXISTS author_role TEXT NOT NULL DEFAULT 'student';
