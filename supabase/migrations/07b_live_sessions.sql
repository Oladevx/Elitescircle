-- ====================================================================
-- KINGDOMMENTOR - PHASE 7B: LIVE SESSIONS (JITSI MEET) MIGRATION SQL
-- ====================================================================

-- 1. CUSTOM ENUMS
CREATE TYPE public.live_session_type AS ENUM ('cohort_class', 'one_on_one_consultation');
CREATE TYPE public.live_session_status AS ENUM ('scheduled', 'live', 'ended', 'cancelled');

-- 2. TABLES

-- Live Sessions Table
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
  recording_duration_seconds INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. RLS POLICIES

ALTER TABLE public.live_sessions ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Enrolled students and host mentors can view live sessions"
  ON public.live_sessions FOR SELECT
  USING (
    auth.uid() = host_mentor_id OR
    (program_id IS NOT NULL AND public.is_enrolled(auth.uid(), program_id)) OR
    (booking_id IS NOT NULL AND EXISTS (SELECT 1 FROM public.consultation_bookings WHERE id = booking_id AND student_id = auth.uid())) OR
    public.is_admin(auth.uid())
  );

CREATE POLICY "Host mentors can create live sessions"
  ON public.live_sessions FOR INSERT
  WITH CHECK (
    auth.uid() = host_mentor_id AND
    EXISTS (SELECT 1 FROM public.mentor_profiles WHERE id = auth.uid() AND verification_status = 'verified')
  );

CREATE POLICY "Host mentors can update their live sessions"
  ON public.live_sessions FOR UPDATE
  USING (auth.uid() = host_mentor_id OR public.is_admin(auth.uid()));

-- 4. SECURITY DEFINER RPCs

-- RPC 1: Verify Access & Get Room Credentials
CREATE OR REPLACE FUNCTION public.get_live_session_access(p_session_id UUID)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_user_id UUID := auth.uid();
  v_session public.live_sessions%ROWTYPE;
  v_is_authorized BOOLEAN := false;
BEGIN
  IF v_user_id IS NULL THEN
    RETURN jsonb_build_object('authorized', false, 'error', 'User must be authenticated');
  END IF;

  SELECT * INTO v_session FROM public.live_sessions WHERE id = p_session_id;

  IF v_session.id IS NULL THEN
    RETURN jsonb_build_object('authorized', false, 'error', 'Session not found');
  END IF;

  -- Verify host mentor OR enrolled student OR admin
  IF v_user_id = v_session.host_mentor_id OR public.is_admin(v_user_id) THEN
    v_is_authorized := true;
  ELSIF v_session.program_id IS NOT NULL AND public.is_enrolled(v_user_id, v_session.program_id) THEN
    v_is_authorized := true;
  ELSIF v_session.booking_id IS NOT NULL AND EXISTS (SELECT 1 FROM public.consultation_bookings WHERE id = v_session.booking_id AND student_id = v_user_id) THEN
    v_is_authorized := true;
  END IF;

  IF NOT v_is_authorized THEN
    RETURN jsonb_build_object('authorized', false, 'error', 'You are not enrolled in this live cohort session.');
  END IF;

  RETURN jsonb_build_object(
    'authorized', true,
    'session_id', v_session.id,
    'room_name', v_session.room_name,
    'title', v_session.title,
    'status', v_session.status,
    'is_host', (v_user_id = v_session.host_mentor_id),
    'fallback_meeting_url', v_session.fallback_meeting_url,
    'jitsi_domain', 'meet.jit.si'
  );
END;
$$;

-- RPC 2: Start Session
CREATE OR REPLACE FUNCTION public.start_live_session(p_session_id UUID)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  UPDATE public.live_sessions
  SET status = 'live', started_at = NOW()
  WHERE id = p_session_id AND (host_mentor_id = auth.uid() OR public.is_admin(auth.uid()));
END;
$$;

-- RPC 3: End Session
CREATE OR REPLACE FUNCTION public.end_live_session(p_session_id UUID)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  UPDATE public.live_sessions
  SET status = 'ended', ended_at = NOW()
  WHERE id = p_session_id AND (host_mentor_id = auth.uid() OR public.is_admin(auth.uid()));
END;
$$;

-- RPC 4: Set Fallback Meeting URL (Zoom / Meet Override)
CREATE OR REPLACE FUNCTION public.set_session_fallback_url(p_session_id UUID, p_url TEXT)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  UPDATE public.live_sessions
  SET fallback_meeting_url = p_url
  WHERE id = p_session_id AND (host_mentor_id = auth.uid() OR public.is_admin(auth.uid()));
END;
$$;

-- 5. INDEXES
CREATE INDEX IF NOT EXISTS idx_live_program ON public.live_sessions (program_id);
CREATE INDEX IF NOT EXISTS idx_live_booking ON public.live_sessions (booking_id);
CREATE INDEX IF NOT EXISTS idx_live_status ON public.live_sessions (status);
