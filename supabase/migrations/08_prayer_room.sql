-- ====================================================================
-- KINGDOMMENTOR - PHASE 8: PRAYER ROOM MIGRATION SQL
-- ====================================================================

-- 1. CUSTOM ENUMS
CREATE TYPE public.prayer_category AS ENUM ('healing', 'deliverance', 'family', 'financial', 'calling_destiny', 'salvation', 'general');
CREATE TYPE public.prayer_visibility AS ENUM ('public_room', 'mentor_only', 'anonymous_public');
CREATE TYPE public.request_kind AS ENUM ('prayer_request', 'praise_report');

-- 2. TABLES

-- Prayer Room Requests Table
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

-- Prayer Room Responses Table
CREATE TABLE IF NOT EXISTS public.prayer_room_responses (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  request_id UUID NOT NULL REFERENCES public.prayer_room_requests(id) ON DELETE CASCADE,
  mentor_id UUID NOT NULL REFERENCES public.mentor_profiles(id) ON DELETE CASCADE,
  scripture_reference TEXT NULL,
  prayer_content TEXT NOT NULL,
  is_private_to_requester BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Intercessor Agreement Clicks Table
CREATE TABLE IF NOT EXISTS public.prayer_agreement_clicks (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  request_id UUID NOT NULL REFERENCES public.prayer_room_requests(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT unique_user_request_agreement UNIQUE (request_id, user_id)
);

-- 3. DB-LEVEL ANONYMITY VIEW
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

-- 4. RLS POLICIES

ALTER TABLE public.prayer_room_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.prayer_room_responses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.prayer_agreement_clicks ENABLE ROW LEVEL SECURITY;

-- Requests Policies
CREATE POLICY "Public can view public prayer requests"
  ON public.prayer_room_requests FOR SELECT
  USING (
    visibility IN ('public_room', 'anonymous_public') OR
    auth.uid() = author_id OR
    auth.uid() = target_mentor_id OR
    public.is_admin(auth.uid())
  );

CREATE POLICY "Authenticated users can submit prayer requests"
  ON public.prayer_room_requests FOR INSERT
  WITH CHECK (auth.uid() IS NOT NULL);

CREATE POLICY "Requesters and mentors can update prayer requests"
  ON public.prayer_room_requests FOR UPDATE
  USING (auth.uid() = author_id OR auth.uid() = target_mentor_id OR public.is_admin(auth.uid()));

-- Responses Policies
CREATE POLICY "View responses based on privacy settings"
  ON public.prayer_room_responses FOR SELECT
  USING (
    is_private_to_requester = false OR
    EXISTS (SELECT 1 FROM public.prayer_room_requests WHERE id = request_id AND author_id = auth.uid()) OR
    EXISTS (SELECT 1 FROM public.mentor_profiles WHERE id = mentor_id AND id = auth.uid()) OR
    public.is_admin(auth.uid())
  );

CREATE POLICY "Verified Mentors can post prayer responses"
  ON public.prayer_room_responses FOR INSERT
  WITH CHECK (
    EXISTS (SELECT 1 FROM public.mentor_profiles WHERE id = auth.uid() AND verification_status = 'verified')
  );

-- 5. RPC FUNCTIONS

-- RPC 1: Submit Prayer Request
CREATE OR REPLACE FUNCTION public.submit_prayer_request(
  p_title TEXT,
  p_content TEXT,
  p_category public.prayer_category DEFAULT 'general',
  p_visibility public.prayer_visibility DEFAULT 'public_room',
  p_is_anonymous BOOLEAN DEFAULT FALSE,
  p_request_kind public.request_kind DEFAULT 'prayer_request',
  p_target_mentor_id UUID DEFAULT NULL
)
RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_user_id UUID := auth.uid();
  v_request_id UUID;
  v_author_id UUID := v_user_id;
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  -- DB-level Privacy: Nullify author_id if anonymous
  IF p_is_anonymous THEN
    v_author_id := NULL;
  END IF;

  INSERT INTO public.prayer_room_requests (
    author_id, is_anonymous, target_mentor_id, request_kind, category, visibility, title, content
  )
  VALUES (
    v_author_id, p_is_anonymous, p_target_mentor_id, p_request_kind, p_category, p_visibility, p_title, p_content
  )
  RETURNING id INTO v_request_id;

  RETURN v_request_id;
END;
$$;

-- RPC 2: Click Standing in Prayer Agreement
CREATE OR REPLACE FUNCTION public.click_standing_in_prayer(p_request_id UUID)
RETURNS INTEGER
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_user_id UUID := auth.uid();
  v_new_count INTEGER;
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  INSERT INTO public.prayer_agreement_clicks (request_id, user_id)
  VALUES (p_request_id, v_user_id)
  ON CONFLICT (request_id, user_id) DO NOTHING;

  UPDATE public.prayer_room_requests
  SET intercessor_count = (SELECT COUNT(*) FROM public.prayer_agreement_clicks WHERE request_id = p_request_id)
  WHERE id = p_request_id
  RETURNING intercessor_count INTO v_new_count;

  RETURN v_new_count;
END;
$$;

-- RPC 3: Respond to Prayer Request (Mentor)
CREATE OR REPLACE FUNCTION public.respond_to_prayer_request(
  p_request_id UUID,
  p_scripture TEXT,
  p_content TEXT,
  p_is_private BOOLEAN DEFAULT FALSE
)
RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_mentor_id UUID := auth.uid();
  v_response_id UUID;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM public.mentor_profiles WHERE id = v_mentor_id AND verification_status = 'verified') THEN
    RAISE EXCEPTION 'Only verified mentors can submit prayer responses';
  END IF;

  INSERT INTO public.prayer_room_responses (
    request_id, mentor_id, scripture_reference, prayer_content, is_private_to_requester
  )
  VALUES (
    p_request_id, v_mentor_id, p_scripture, p_content, p_is_private
  )
  RETURNING id INTO v_response_id;

  RETURN v_response_id;
END;
$$;

-- RPC 4: Mark Prayer Answered (Praise Report Transition)
CREATE OR REPLACE FUNCTION public.mark_prayer_answered(p_request_id UUID)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  UPDATE public.prayer_room_requests
  SET is_answered = true, request_kind = 'praise_report'
  WHERE id = p_request_id AND (author_id = auth.uid() OR public.is_admin(auth.uid()));
END;
$$;

-- 6. INDEXES
CREATE INDEX IF NOT EXISTS idx_prayer_category ON public.prayer_room_requests (category);
CREATE INDEX IF NOT EXISTS idx_prayer_visibility ON public.prayer_room_requests (visibility);
CREATE INDEX IF NOT EXISTS idx_responses_request ON public.prayer_room_responses (request_id);
