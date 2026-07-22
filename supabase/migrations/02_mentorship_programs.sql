-- ====================================================================
-- KINGDOMMENTOR - PHASE 2: MENTORSHIP PROGRAMS & COHORTS MIGRATION SQL
-- ====================================================================

-- 1. CUSTOM ENUMS
CREATE TYPE public.program_type AS ENUM ('free', 'paid_one_time', 'paid_monthly');
CREATE TYPE public.program_status AS ENUM ('draft', 'published', 'full', 'closed', 'archived');
CREATE TYPE public.enrollment_status AS ENUM ('active', 'completed', 'dropped', 'refunded');

-- 2. TABLES

-- Mentorship Programs Table
CREATE TABLE IF NOT EXISTS public.mentorship_programs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  mentor_id UUID NOT NULL REFERENCES public.mentor_profiles(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  program_type public.program_type NOT NULL DEFAULT 'free',
  price NUMERIC(10,2) NOT NULL DEFAULT 0.00,
  currency TEXT NOT NULL DEFAULT 'USD',
  max_students INTEGER NOT NULL DEFAULT 0, -- 0 = unlimited
  enrolled_count INTEGER NOT NULL DEFAULT 0,
  duration_weeks INTEGER NOT NULL DEFAULT 4,
  weekly_schedule JSONB NOT NULL DEFAULT '{}'::jsonb,
  status public.program_status NOT NULL DEFAULT 'draft',
  banner_image_url TEXT NULL,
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
  enrolled_price NUMERIC(10,2) NOT NULL DEFAULT 0.00,
  completed_at TIMESTAMPTZ NULL,
  CONSTRAINT unique_student_program UNIQUE(program_id, student_id)
);

-- Cohort Announcements Table
CREATE TABLE IF NOT EXISTS public.cohort_announcements (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  program_id UUID NOT NULL REFERENCES public.mentorship_programs(id) ON DELETE CASCADE,
  mentor_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  content TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. HELPER FUNCTIONS & RLS POLICIES

ALTER TABLE public.mentorship_programs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mentorship_enrollments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cohort_announcements ENABLE ROW LEVEL SECURITY;

-- Helper: Check if user is enrolled in program
CREATE OR REPLACE FUNCTION public.is_enrolled(p_user_id UUID, p_program_id UUID)
RETURNS BOOLEAN
LANGUAGE sql
SECURITY DEFINER
STABLE
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.mentorship_enrollments
    WHERE student_id = p_user_id AND program_id = p_program_id AND status = 'active'
  );
$$;

-- RLS: Programs
CREATE POLICY "Public can view published and full programs"
  ON public.mentorship_programs FOR SELECT
  USING (status IN ('published', 'full') OR auth.uid() = mentor_id OR public.is_admin(auth.uid()));

CREATE POLICY "Verified Mentors can insert programs"
  ON public.mentorship_programs FOR INSERT
  WITH CHECK (
    auth.uid() = mentor_id AND
    EXISTS (
      SELECT 1 FROM public.mentor_profiles 
      WHERE id = auth.uid() AND verification_status = 'verified'
    )
  );

CREATE POLICY "Mentors can update their own programs"
  ON public.mentorship_programs FOR UPDATE
  USING (auth.uid() = mentor_id);

CREATE POLICY "Mentors can delete their own programs"
  ON public.mentorship_programs FOR DELETE
  USING (auth.uid() = mentor_id);

-- RLS: Enrollments
CREATE POLICY "Students and Mentors can view their enrollments"
  ON public.mentorship_enrollments FOR SELECT
  USING (
    auth.uid() = student_id OR 
    EXISTS (SELECT 1 FROM public.mentorship_programs WHERE id = program_id AND mentor_id = auth.uid()) OR
    public.is_admin(auth.uid())
  );

-- Direct INSERT on enrollments disabled; must go via enroll_in_program RPC for atomic capacity locking
CREATE POLICY "No direct insert on enrollments"
  ON public.mentorship_enrollments FOR INSERT
  WITH CHECK (false);

-- RLS: Announcements
CREATE POLICY "Mentors and enrolled students can view announcements"
  ON public.cohort_announcements FOR SELECT
  USING (
    EXISTS (SELECT 1 FROM public.mentorship_programs WHERE id = program_id AND mentor_id = auth.uid()) OR
    public.is_enrolled(auth.uid(), program_id) OR
    public.is_admin(auth.uid())
  );

CREATE POLICY "Mentors can insert announcements"
  ON public.cohort_announcements FOR INSERT
  WITH CHECK (
    auth.uid() = mentor_id AND
    EXISTS (SELECT 1 FROM public.mentorship_programs WHERE id = program_id AND mentor_id = auth.uid())
  );

-- 4. SECURITY DEFINER RPC FUNCTIONS

-- RPC 1: Atomic Enrollment to Prevent Race Conditions on Last Slots
CREATE OR REPLACE FUNCTION public.enroll_in_program(p_program_id UUID)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_student_id UUID := auth.uid();
  v_program public.mentorship_programs%ROWTYPE;
  v_enrollment_id UUID;
BEGIN
  IF v_student_id IS NULL THEN
    RETURN jsonb_build_object('success', false, 'error', 'User must be authenticated');
  END IF;

  -- Lock program row for update to ensure atomic capacity check
  SELECT * INTO v_program
  FROM public.mentorship_programs
  WHERE id = p_program_id
  FOR UPDATE;

  IF v_program.id IS NULL THEN
    RETURN jsonb_build_object('success', false, 'error', 'Program not found');
  END IF;

  IF v_program.status != 'published' THEN
    RETURN jsonb_build_object('success', false, 'error', 'Program is not open for enrollment');
  END IF;

  IF v_program.max_students > 0 AND v_program.enrolled_count >= v_program.max_students THEN
    -- Auto mark status as full
    UPDATE public.mentorship_programs SET status = 'full' WHERE id = p_program_id;
    RETURN jsonb_build_object('success', false, 'error', 'Cohort capacity has been reached');
  END IF;

  -- Check if already enrolled
  IF EXISTS (SELECT 1 FROM public.mentorship_enrollments WHERE program_id = p_program_id AND student_id = v_student_id) THEN
    RETURN jsonb_build_object('success', false, 'error', 'You are already enrolled in this program');
  END IF;

  -- Insert enrollment record
  INSERT INTO public.mentorship_enrollments (program_id, student_id, enrolled_price, status)
  VALUES (p_program_id, v_student_id, v_program.price, 'active')
  RETURNING id INTO v_enrollment_id;

  -- Increment enrolled count
  UPDATE public.mentorship_programs
  SET 
    enrolled_count = enrolled_count + 1,
    status = CASE 
      WHEN max_students > 0 AND (enrolled_count + 1) >= max_students THEN 'full'::public.program_status 
      ELSE 'published'::public.program_status 
    END,
    updated_at = NOW()
  WHERE id = p_program_id;

  RETURN jsonb_build_object('success', true, 'enrollment_id', v_enrollment_id);
END;
$$;

-- RPC 2: Create or Update Program
CREATE OR REPLACE FUNCTION public.create_or_update_program(
  p_program_id UUID DEFAULT NULL,
  p_title TEXT DEFAULT '',
  p_description TEXT DEFAULT '',
  p_program_type public.program_type DEFAULT 'free',
  p_price NUMERIC DEFAULT 0.00,
  p_max_students INTEGER DEFAULT 0,
  p_duration_weeks INTEGER DEFAULT 4,
  p_weekly_schedule JSONB DEFAULT '{}'::jsonb,
  p_banner_image_url TEXT DEFAULT NULL
)
RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_mentor_id UUID := auth.uid();
  v_result_id UUID;
BEGIN
  IF v_mentor_id IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  -- Ensure mentor is verified
  IF NOT EXISTS (SELECT 1 FROM public.mentor_profiles WHERE id = v_mentor_id AND verification_status = 'verified') THEN
    RAISE EXCEPTION 'Only verified mentors can create or edit programs';
  END IF;

  IF p_program_id IS NULL THEN
    INSERT INTO public.mentorship_programs (
      mentor_id, title, description, program_type, price, max_students, 
      duration_weeks, weekly_schedule, banner_image_url, status
    )
    VALUES (
      v_mentor_id, p_title, p_description, p_program_type, p_price, p_max_students, 
      p_duration_weeks, p_weekly_schedule, p_banner_image_url, 'draft'
    )
    RETURNING id INTO v_result_id;
  ELSE
    UPDATE public.mentorship_programs
    SET 
      title = p_title,
      description = p_description,
      program_type = p_program_type,
      price = p_price,
      max_students = p_max_students,
      duration_weeks = p_duration_weeks,
      weekly_schedule = p_weekly_schedule,
      banner_image_url = p_banner_image_url,
      updated_at = NOW()
    WHERE id = p_program_id AND mentor_id = v_mentor_id
    RETURNING id INTO v_result_id;
  END IF;

  RETURN v_result_id;
END;
$$;

-- RPC 3: Change Program Status
CREATE OR REPLACE FUNCTION public.change_program_status(
  p_program_id UUID,
  p_new_status public.program_status
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_mentor_id UUID := auth.uid();
BEGIN
  IF v_mentor_id IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  UPDATE public.mentorship_programs
  SET status = p_new_status, updated_at = NOW()
  WHERE id = p_program_id AND (mentor_id = v_mentor_id OR public.is_admin(v_mentor_id));
END;
$$;

-- RPC 4: Remove Student from Cohort
CREATE OR REPLACE FUNCTION public.remove_student_from_cohort(
  p_program_id UUID,
  p_student_id UUID
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_mentor_id UUID := auth.uid();
BEGIN
  -- Verify execution by mentor or admin
  IF NOT EXISTS (SELECT 1 FROM public.mentorship_programs WHERE id = p_program_id AND mentor_id = v_mentor_id) 
     AND NOT public.is_admin(v_mentor_id) THEN
    RAISE EXCEPTION 'Unauthorized to manage cohort roster';
  END IF;

  UPDATE public.mentorship_enrollments
  SET status = 'dropped'
  WHERE program_id = p_program_id AND student_id = p_student_id;

  -- Decrement enrolled count and reopen status if full
  UPDATE public.mentorship_programs
  SET 
    enrolled_count = GREATEST(0, enrolled_count - 1),
    status = CASE WHEN status = 'full' THEN 'published'::public.program_status ELSE status END,
    updated_at = NOW()
  WHERE id = p_program_id;
END;
$$;

-- 5. INDEXES FOR PERFORMANCE
CREATE INDEX IF NOT EXISTS idx_programs_mentor_id ON public.mentorship_programs (mentor_id);
CREATE INDEX IF NOT EXISTS idx_programs_status ON public.mentorship_programs (status);
CREATE INDEX IF NOT EXISTS idx_enrollments_student ON public.mentorship_enrollments (student_id);
CREATE INDEX IF NOT EXISTS idx_enrollments_program ON public.mentorship_enrollments (program_id);
