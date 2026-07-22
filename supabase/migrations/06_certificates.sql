-- ====================================================================
-- KINGDOMMENTOR - PHASE 6: AUTOMATIC CERTIFICATES MIGRATION SQL
-- ====================================================================

-- 1. CUSTOM ENUMS
CREATE TYPE public.certificate_status AS ENUM ('issued', 'revoked');

-- 2. TABLES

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
  revoked_at TIMESTAMPTZ NULL,
  revoked_reason TEXT NULL,
  CONSTRAINT unique_student_program_cert UNIQUE (program_id, student_id)
);

-- Certificate Templates Table
CREATE TABLE IF NOT EXISTS public.certificate_templates (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  mentor_id UUID NOT NULL REFERENCES public.mentor_profiles(id) ON DELETE CASCADE,
  signature_image_url TEXT NULL,
  ministry_seal_url TEXT NULL,
  border_style TEXT NOT NULL DEFAULT 'royal_gold',
  custom_text TEXT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. RLS POLICIES

ALTER TABLE public.certificates ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.certificate_templates ENABLE ROW LEVEL SECURITY;

-- Certificates Policies: Public SELECT allowed by verification_code for public verifier
CREATE POLICY "Public can view valid certificates by code"
  ON public.certificates FOR SELECT
  USING (true);

CREATE POLICY "Direct insert on certificates disabled"
  ON public.certificates FOR INSERT
  WITH CHECK (false);

CREATE POLICY "Admins can update certificates"
  ON public.certificates FOR UPDATE
  USING (public.is_admin(auth.uid()));

-- Templates Policies
CREATE POLICY "Mentors can manage their certificate template"
  ON public.certificate_templates FOR ALL
  USING (auth.uid() = mentor_id OR public.is_admin(auth.uid()));

-- 4. SECURITY DEFINER RPC: Check Completion & Auto-Issue Certificate
CREATE OR REPLACE FUNCTION public.check_and_issue_certificate(p_program_id UUID)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_student_id UUID := auth.uid();
  v_total_lessons INTEGER := 0;
  v_completed_lessons INTEGER := 0;
  v_program public.mentorship_programs%ROWTYPE;
  v_mentor_profile public.profiles%ROWTYPE;
  v_mentor_details public.mentor_profiles%ROWTYPE;
  v_student_profile public.profiles%ROWTYPE;
  v_code TEXT;
  v_cert_id UUID;
  v_pdf_url TEXT;
BEGIN
  IF v_student_id IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  -- 1. Count total lessons
  SELECT COUNT(*) INTO v_total_lessons FROM public.curriculum_lessons WHERE program_id = p_program_id;

  IF v_total_lessons = 0 THEN
    RETURN jsonb_build_object('issued', false, 'reason', 'Program has no published lessons');
  END IF;

  -- 2. Count completed lessons for student
  SELECT COUNT(DISTINCT lp.lesson_id) INTO v_completed_lessons
  FROM public.lesson_progress lp
  JOIN public.curriculum_lessons cl ON cl.id = lp.lesson_id
  WHERE cl.program_id = p_program_id AND lp.student_id = v_student_id AND lp.is_completed = true;

  IF v_completed_lessons < v_total_lessons THEN
    RETURN jsonb_build_object('issued', false, 'reason', format('Incomplete curriculum: %s of %s completed', v_completed_lessons, v_total_lessons));
  END IF;

  -- 3. Fetch Snapshots
  SELECT * INTO v_program FROM public.mentorship_programs WHERE id = p_program_id;
  SELECT * INTO v_mentor_profile FROM public.profiles WHERE id = v_program.mentor_id;
  SELECT * INTO v_mentor_details FROM public.mentor_profiles WHERE id = v_program.mentor_id;
  SELECT * INTO v_student_profile FROM public.profiles WHERE id = v_student_id;

  -- Generate unique verification code e.g. KM-2026-X8Y9Z0
  v_code := 'KM-' || TO_CHAR(NOW(), 'YYYY') || '-' || UPPER(SUBSTRING(MD5(RANDOM()::text || NOW()::text) FROM 1 FOR 6));
  v_pdf_url := 'https://storage.kingdommentor.org/certificates/' || v_code || '.pdf';

  -- 4. Insert Certificate record
  INSERT INTO public.certificates (
    verification_code, program_id, student_id, mentor_id,
    student_name_snapshot, program_title_snapshot, mentor_name_snapshot, mentor_title_snapshot,
    pdf_url, status
  )
  VALUES (
    v_code, p_program_id, v_student_id, v_program.mentor_id,
    v_student_profile.full_name, v_program.title, v_mentor_profile.full_name, v_mentor_details.primary_title::text,
    v_pdf_url, 'issued'
  )
  ON CONFLICT (program_id, student_id) DO UPDATE SET status = 'issued'
  RETURNING id INTO v_cert_id;

  RETURN jsonb_build_object('issued', true, 'certificate_id', v_cert_id, 'verification_code', v_code, 'pdf_url', v_pdf_url);
END;
$$;

-- 5. INDEXES
CREATE INDEX IF NOT EXISTS idx_certificates_code ON public.certificates (verification_code);
CREATE INDEX IF NOT EXISTS idx_certificates_student ON public.certificates (student_id);
