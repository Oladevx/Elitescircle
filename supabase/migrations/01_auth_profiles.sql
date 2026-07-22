-- ====================================================================
-- KINGDOMMENTOR - PHASE 1: AUTH & PROFILES MIGRATION SQL
-- ====================================================================

-- 1. CUSTOM ENUMS
CREATE TYPE public.user_role AS ENUM ('student', 'mentor', 'admin');

CREATE TYPE public.mentor_title AS ENUM (
  'pastor', 
  'apostle', 
  'prophet', 
  'evangelist', 
  'teacher', 
  'ministry_leader', 
  'entrepreneur', 
  'coach', 
  'author', 
  'worship_leader'
);

CREATE TYPE public.verification_status AS ENUM ('unverified', 'pending', 'verified', 'rejected');

-- 2. TABLES

-- Base Profiles Table (Extends auth.users)
CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email TEXT NOT NULL UNIQUE,
  full_name TEXT NOT NULL DEFAULT '',
  avatar_url TEXT NULL,
  phone_number TEXT NULL,
  roles public.user_role[] NOT NULL DEFAULT '{student}',
  active_role public.user_role NOT NULL DEFAULT 'student',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Student Profiles Table
CREATE TABLE IF NOT EXISTS public.student_profiles (
  id UUID PRIMARY KEY REFERENCES public.profiles(id) ON DELETE CASCADE,
  bio TEXT NULL,
  interests TEXT[] NOT NULL DEFAULT '{}',
  spiritual_goals TEXT NULL,
  country TEXT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Mentor Profiles Table
CREATE TABLE IF NOT EXISTS public.mentor_profiles (
  id UUID PRIMARY KEY REFERENCES public.profiles(id) ON DELETE CASCADE,
  ministry_name TEXT NOT NULL DEFAULT '',
  primary_title public.mentor_title NOT NULL DEFAULT 'ministry_leader',
  secondary_titles public.mentor_title[] NOT NULL DEFAULT '{}',
  biography TEXT NOT NULL DEFAULT '',
  years_in_ministry INTEGER NOT NULL DEFAULT 0,
  testimonies JSONB NOT NULL DEFAULT '[]'::jsonb,
  social_links JSONB NOT NULL DEFAULT '{}'::jsonb,
  verification_status public.verification_status NOT NULL DEFAULT 'unverified',
  verification_rejection_reason TEXT NULL,
  verified_at TIMESTAMPTZ NULL,
  verified_by UUID NULL REFERENCES public.profiles(id) ON DELETE SET NULL,
  aggregate_rating NUMERIC(3,2) NOT NULL DEFAULT 0.00,
  total_reviews INTEGER NOT NULL DEFAULT 0,
  total_students INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Mentor Verification Applications Table
CREATE TABLE IF NOT EXISTS public.mentor_verification_applications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  mentor_id UUID NOT NULL REFERENCES public.mentor_profiles(id) ON DELETE CASCADE,
  id_document_url TEXT NOT NULL,
  recommendation_letter_url TEXT NULL,
  ministry_website_or_social TEXT NOT NULL,
  statement_of_faith_accepted BOOLEAN NOT NULL DEFAULT FALSE,
  status public.verification_status NOT NULL DEFAULT 'pending',
  admin_notes TEXT NULL,
  submitted_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  reviewed_at TIMESTAMPTZ NULL
);

-- 3. HELPER FUNCTIONS FOR RLS & SECURITY
CREATE OR REPLACE FUNCTION public.is_admin(p_user_id UUID)
RETURNS BOOLEAN
LANGUAGE sql
SECURITY DEFINER
STABLE
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.profiles
    WHERE id = p_user_id AND 'admin' = ANY(roles)
  );
$$;

-- 4. AUTOMATED PROFILE CREATION TRIGGER
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  -- Insert base profile
  INSERT INTO public.profiles (id, email, full_name, avatar_url, roles, active_role)
  VALUES (
    NEW.id,
    NEW.email,
    COALESCE(NEW.raw_user_meta_data->>'full_name', ''),
    NEW.raw_user_meta_data->>'avatar_url',
    '{student}',
    'student'
  )
  ON CONFLICT (id) DO NOTHING;

  -- Insert default student profile
  INSERT INTO public.student_profiles (id)
  VALUES (NEW.id)
  ON CONFLICT (id) DO NOTHING;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- 5. ROW LEVEL SECURITY (RLS) POLICIES

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.student_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mentor_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mentor_verification_applications ENABLE ROW LEVEL SECURITY;

-- Profiles Policies
CREATE POLICY "Public profiles are viewable by everyone" 
  ON public.profiles FOR SELECT USING (true);

CREATE POLICY "Users can update their own non-sensitive profile info" 
  ON public.profiles FOR UPDATE 
  USING (auth.uid() = id)
  WITH CHECK (
    auth.uid() = id AND 
    roles = (SELECT roles FROM public.profiles WHERE id = auth.uid())
  );

-- Student Profiles Policies
CREATE POLICY "Student profiles are viewable by authenticated users" 
  ON public.student_profiles FOR SELECT 
  USING (auth.role() = 'authenticated');

CREATE POLICY "Users can update their own student profile" 
  ON public.student_profiles FOR UPDATE 
  USING (auth.uid() = id);

-- Mentor Profiles Policies
CREATE POLICY "Mentor profiles are publicly viewable" 
  ON public.mentor_profiles FOR SELECT 
  USING (true);

CREATE POLICY "Mentors can update their own mentor profile info" 
  ON public.mentor_profiles FOR UPDATE 
  USING (auth.uid() = id)
  WITH CHECK (
    auth.uid() = id AND
    verification_status = (SELECT verification_status FROM public.mentor_profiles WHERE id = auth.uid()) AND
    verified_at IS NOT DISTINCT FROM (SELECT verified_at FROM public.mentor_profiles WHERE id = auth.uid()) AND
    verified_by IS NOT DISTINCT FROM (SELECT verified_by FROM public.mentor_profiles WHERE id = auth.uid())
  );

-- Verification Applications Policies
CREATE POLICY "Mentors can view their own applications" 
  ON public.mentor_verification_applications FOR SELECT 
  USING (auth.uid() = mentor_id OR public.is_admin(auth.uid()));

CREATE POLICY "Mentors can insert their own application" 
  ON public.mentor_verification_applications FOR INSERT 
  WITH CHECK (auth.uid() = mentor_id);

CREATE POLICY "Admins can update applications" 
  ON public.mentor_verification_applications FOR UPDATE 
  USING (public.is_admin(auth.uid()));

-- 6. SECURITY DEFINER RPC FUNCTIONS

-- RPC 1: Submit Mentor Application
CREATE OR REPLACE FUNCTION public.submit_mentor_application(
  p_ministry_name TEXT,
  p_primary_title public.mentor_title,
  p_biography TEXT,
  p_years_in_ministry INTEGER,
  p_social_links JSONB,
  p_id_document_url TEXT,
  p_recommendation_letter_url TEXT,
  p_ministry_website TEXT
)
RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_user_id UUID := auth.uid();
  v_app_id UUID;
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'User must be authenticated to submit a mentor application';
  END IF;

  -- Upsert mentor profile record
  INSERT INTO public.mentor_profiles (
    id, ministry_name, primary_title, biography, years_in_ministry, 
    social_links, verification_status
  )
  VALUES (
    v_user_id, p_ministry_name, p_primary_title, p_biography, p_years_in_ministry, 
    p_social_links, 'pending'
  )
  ON CONFLICT (id) DO UPDATE SET
    ministry_name = EXCLUDED.ministry_name,
    primary_title = EXCLUDED.primary_title,
    biography = EXCLUDED.biography,
    years_in_ministry = EXCLUDED.years_in_ministry,
    social_links = EXCLUDED.social_links,
    verification_status = 'pending',
    verification_rejection_reason = NULL,
    updated_at = NOW();

  -- Insert verification application
  INSERT INTO public.mentor_verification_applications (
    mentor_id, id_document_url, recommendation_letter_url, ministry_website_or_social, status
  )
  VALUES (
    v_user_id, p_id_document_url, p_recommendation_letter_url, p_ministry_website, 'pending'
  )
  RETURNING id INTO v_app_id;

  RETURN v_app_id;
END;
$$;

-- RPC 2: Admin Review Mentor Application
CREATE OR REPLACE FUNCTION public.review_mentor_application(
  p_application_id UUID,
  p_approved BOOLEAN,
  p_rejection_reason TEXT DEFAULT NULL,
  p_admin_notes TEXT DEFAULT NULL
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_admin_id UUID := auth.uid();
  v_mentor_id UUID;
  v_status public.verification_status;
BEGIN
  IF NOT public.is_admin(v_admin_id) THEN
    RAISE EXCEPTION 'Only administrators can review mentor applications';
  END IF;

  SELECT mentor_id INTO v_mentor_id
  FROM public.mentor_verification_applications
  WHERE id = p_application_id
  FOR UPDATE;

  IF v_mentor_id IS NULL THEN
    RAISE EXCEPTION 'Application not found';
  END IF;

  v_status := CASE WHEN p_approved THEN 'verified'::public.verification_status ELSE 'rejected'::public.verification_status END;

  -- Update application record
  UPDATE public.mentor_verification_applications
  SET 
    status = v_status,
    admin_notes = p_admin_notes,
    reviewed_at = NOW()
  WHERE id = p_application_id;

  -- Update mentor profile record
  UPDATE public.mentor_profiles
  SET 
    verification_status = v_status,
    verification_rejection_reason = CASE WHEN p_approved THEN NULL ELSE p_rejection_reason END,
    verified_at = CASE WHEN p_approved THEN NOW() ELSE NULL END,
    verified_by = CASE WHEN p_approved THEN v_admin_id ELSE NULL END,
    updated_at = NOW()
  WHERE id = v_mentor_id;

  -- If approved, ensure 'mentor' role is included in profiles table
  IF p_approved THEN
    UPDATE public.profiles
    SET 
      roles = ARRAY(SELECT DISTINCT unnest(roles || '{mentor}'::public.user_role[])),
      active_role = 'mentor',
      updated_at = NOW()
    WHERE id = v_mentor_id;
  END IF;
END;
$$;

-- RPC 3: Switch Active Role
CREATE OR REPLACE FUNCTION public.switch_active_role(p_new_role public.user_role)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_user_id UUID := auth.uid();
  v_user_roles public.user_role[];
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  SELECT roles INTO v_user_roles FROM public.profiles WHERE id = v_user_id;

  IF NOT (p_new_role = ANY(v_user_roles)) THEN
    RAISE EXCEPTION 'User does not possess the requested role %', p_new_role;
  END IF;

  UPDATE public.profiles
  SET active_role = p_new_role, updated_at = NOW()
  WHERE id = v_user_id;
END;
$$;

-- 7. INDEXES FOR PERFORMANCE
CREATE INDEX IF NOT EXISTS idx_profiles_roles ON public.profiles USING GIN (roles);
CREATE INDEX IF NOT EXISTS idx_mentor_profiles_status ON public.mentor_profiles (verification_status);
CREATE INDEX IF NOT EXISTS idx_mentor_apps_mentor_id ON public.mentor_verification_applications (mentor_id);
CREATE INDEX IF NOT EXISTS idx_mentor_apps_status ON public.mentor_verification_applications (status);
