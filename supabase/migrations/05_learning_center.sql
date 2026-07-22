-- ====================================================================
-- KINGDOMMENTOR - PHASE 5: LEARNING CENTER LMS MIGRATION SQL
-- ====================================================================

-- 1. CUSTOM ENUMS
CREATE TYPE public.content_type AS ENUM ('video', 'audio', 'pdf', 'slides', 'quiz', 'assignment');
CREATE TYPE public.drip_type AS ENUM ('all_at_once', 'drip_weekly', 'drip_calendar_date');
CREATE TYPE public.submission_status AS ENUM ('submitted', 'graded', 'resubmission_required');

-- 2. TABLES

-- Curriculum Modules
CREATE TABLE IF NOT EXISTS public.curriculum_modules (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  program_id UUID NOT NULL REFERENCES public.mentorship_programs(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  description TEXT NULL,
  order_index INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Curriculum Lessons
CREATE TABLE IF NOT EXISTS public.curriculum_lessons (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  module_id UUID NOT NULL REFERENCES public.curriculum_modules(id) ON DELETE CASCADE,
  program_id UUID NOT NULL REFERENCES public.mentorship_programs(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  content_type public.content_type NOT NULL,
  r2_storage_key TEXT NULL,
  body_text TEXT NULL,
  order_index INTEGER NOT NULL DEFAULT 0,
  duration_seconds INTEGER NOT NULL DEFAULT 0,
  drip_type public.drip_type NOT NULL DEFAULT 'all_at_once',
  drip_delay_days INTEGER NOT NULL DEFAULT 0,
  drip_calendar_date TIMESTAMPTZ NULL,
  is_preview BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Assignments Table
CREATE TABLE IF NOT EXISTS public.assignments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  lesson_id UUID NOT NULL REFERENCES public.curriculum_lessons(id) ON DELETE CASCADE,
  instructions TEXT NOT NULL,
  max_score INTEGER NOT NULL DEFAULT 100,
  allow_file_upload BOOLEAN NOT NULL DEFAULT TRUE
);

-- Assignment Submissions Table
CREATE TABLE IF NOT EXISTS public.assignment_submissions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  assignment_id UUID NOT NULL REFERENCES public.assignments(id) ON DELETE CASCADE,
  student_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  submission_text TEXT NULL,
  file_url TEXT NULL,
  score INTEGER NULL,
  feedback TEXT NULL,
  status public.submission_status NOT NULL DEFAULT 'submitted',
  submitted_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  graded_at TIMESTAMPTZ NULL
);

-- Quizzes Table
CREATE TABLE IF NOT EXISTS public.quizzes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  lesson_id UUID NOT NULL REFERENCES public.curriculum_lessons(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  passing_score_percentage INTEGER NOT NULL DEFAULT 70,
  max_retries INTEGER NOT NULL DEFAULT 3
);

-- Quiz Questions Table
CREATE TABLE IF NOT EXISTS public.quiz_questions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  quiz_id UUID NOT NULL REFERENCES public.quizzes(id) ON DELETE CASCADE,
  question_text TEXT NOT NULL,
  options JSONB NOT NULL,
  correct_option_id TEXT NOT NULL,
  explanation TEXT NULL
);

-- Quiz Submissions Table
CREATE TABLE IF NOT EXISTS public.quiz_submissions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  quiz_id UUID NOT NULL REFERENCES public.quizzes(id) ON DELETE CASCADE,
  student_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  score_percentage INTEGER NOT NULL,
  passed BOOLEAN NOT NULL,
  answers JSONB NOT NULL,
  attempt_number INTEGER NOT NULL DEFAULT 1,
  submitted_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Lesson Progress Tracking
CREATE TABLE IF NOT EXISTS public.lesson_progress (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  student_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  lesson_id UUID NOT NULL REFERENCES public.curriculum_lessons(id) ON DELETE CASCADE,
  is_completed BOOLEAN NOT NULL DEFAULT FALSE,
  watch_duration_seconds INTEGER NOT NULL DEFAULT 0,
  last_position_seconds INTEGER NOT NULL DEFAULT 0,
  completed_at TIMESTAMPTZ NULL,
  CONSTRAINT unique_student_lesson UNIQUE (student_id, lesson_id)
);

-- 3. RLS POLICIES

ALTER TABLE public.curriculum_modules ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.curriculum_lessons ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.assignments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.assignment_submissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quizzes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quiz_questions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quiz_submissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.lesson_progress ENABLE ROW LEVEL SECURITY;

-- Modules & Lessons Policies
CREATE POLICY "Students and Mentors can view curriculum modules"
  ON public.curriculum_modules FOR SELECT
  USING (
    EXISTS (SELECT 1 FROM public.mentorship_programs WHERE id = program_id AND mentor_id = auth.uid()) OR
    public.is_enrolled(auth.uid(), program_id) OR
    public.is_admin(auth.uid())
  );

CREATE POLICY "Mentors can manage curriculum modules"
  ON public.curriculum_modules FOR ALL
  USING (EXISTS (SELECT 1 FROM public.mentorship_programs WHERE id = program_id AND mentor_id = auth.uid()) OR public.is_admin(auth.uid()));

CREATE POLICY "Students and Mentors can view lessons"
  ON public.curriculum_lessons FOR SELECT
  USING (
    is_preview = true OR
    EXISTS (SELECT 1 FROM public.mentorship_programs WHERE id = program_id AND mentor_id = auth.uid()) OR
    public.is_enrolled(auth.uid(), program_id) OR
    public.is_admin(auth.uid())
  );

CREATE POLICY "Mentors can manage lessons"
  ON public.curriculum_lessons FOR ALL
  USING (EXISTS (SELECT 1 FROM public.mentorship_programs WHERE id = program_id AND mentor_id = auth.uid()) OR public.is_admin(auth.uid()));

-- Submissions Policies
CREATE POLICY "Students and Mentors can view assignment submissions"
  ON public.assignment_submissions FOR SELECT
  USING (
    auth.uid() = student_id OR
    EXISTS (
      SELECT 1 FROM public.assignments a
      JOIN public.curriculum_lessons cl ON cl.id = a.lesson_id
      JOIN public.mentorship_programs mp ON mp.id = cl.program_id
      WHERE a.id = assignment_id AND mp.mentor_id = auth.uid()
    ) OR
    public.is_admin(auth.uid())
  );

CREATE POLICY "Students can submit assignments"
  ON public.assignment_submissions FOR INSERT
  WITH CHECK (auth.uid() = student_id);

CREATE POLICY "Mentors can grade assignment submissions"
  ON public.assignment_submissions FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM public.assignments a
      JOIN public.curriculum_lessons cl ON cl.id = a.lesson_id
      JOIN public.mentorship_programs mp ON mp.id = cl.program_id
      WHERE a.id = assignment_id AND mp.mentor_id = auth.uid()
    ) OR public.is_admin(auth.uid())
  );

-- Progress Policies
CREATE POLICY "Students can view and update their lesson progress"
  ON public.lesson_progress FOR ALL
  USING (auth.uid() = student_id OR public.is_admin(auth.uid()));

-- 4. SECURITY DEFINER RPCs

-- RPC 1: Update Lesson Progress & Auto-Complete (80%+ threshold)
CREATE OR REPLACE FUNCTION public.update_lesson_progress(
  p_lesson_id UUID,
  p_position_seconds INTEGER,
  p_watch_seconds INTEGER,
  p_force_complete BOOLEAN DEFAULT FALSE
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_student_id UUID := auth.uid();
  v_duration INTEGER;
  v_is_completed BOOLEAN := false;
BEGIN
  IF v_student_id IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  SELECT duration_seconds INTO v_duration FROM public.curriculum_lessons WHERE id = p_lesson_id;

  IF p_force_complete OR (v_duration > 0 AND p_watch_seconds >= (v_duration * 0.80)) THEN
    v_is_completed := true;
  END IF;

  INSERT INTO public.lesson_progress (
    student_id, lesson_id, is_completed, watch_duration_seconds, last_position_seconds, completed_at
  )
  VALUES (
    v_student_id, p_lesson_id, v_is_completed, p_watch_seconds, p_position_seconds, 
    CASE WHEN v_is_completed THEN NOW() ELSE NULL END
  )
  ON CONFLICT (student_id, lesson_id) DO UPDATE SET
    watch_duration_seconds = GREATEST(lesson_progress.watch_duration_seconds, EXCLUDED.watch_duration_seconds),
    last_position_seconds = EXCLUDED.last_position_seconds,
    is_completed = lesson_progress.is_completed OR v_is_completed,
    completed_at = CASE WHEN (lesson_progress.is_completed OR v_is_completed) THEN COALESCE(lesson_progress.completed_at, NOW()) ELSE NULL END;

  RETURN jsonb_build_object('is_completed', v_is_completed);
END;
$$;

-- RPC 2: Server-Side Quiz Auto-Grading & Submission
CREATE OR REPLACE FUNCTION public.submit_quiz(
  p_quiz_id UUID,
  p_answers JSONB -- e.g. { "question_id_1": "option_a", "question_id_2": "option_c" }
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_student_id UUID := auth.uid();
  v_quiz public.quizzes%ROWTYPE;
  v_q RECORD;
  v_total_questions INTEGER := 0;
  v_correct_count INTEGER := 0;
  v_score_pct INTEGER := 0;
  v_passed BOOLEAN := false;
  v_attempts INTEGER := 0;
  v_user_ans TEXT;
BEGIN
  IF v_student_id IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  SELECT * INTO v_quiz FROM public.quizzes WHERE id = p_quiz_id;

  SELECT COUNT(*) INTO v_attempts FROM public.quiz_submissions WHERE quiz_id = p_quiz_id AND student_id = v_student_id;
  IF v_quiz.max_retries > 0 AND v_attempts >= v_quiz.max_retries THEN
    RAISE EXCEPTION 'Maximum quiz retries (% attempts) reached', v_quiz.max_retries;
  END IF;

  FOR v_q IN SELECT id, correct_option_id FROM public.quiz_questions WHERE quiz_id = p_quiz_id LOOP
    v_total_questions := v_total_questions + 1;
    v_user_ans := p_answers->>v_q.id::text;
    IF v_user_ans IS NOT NULL AND v_user_ans = v_q.correct_option_id THEN
      v_correct_count := v_correct_count + 1;
    END IF;
  END LOOP;

  IF v_total_questions > 0 THEN
    v_score_pct := ROUND((v_correct_count::numeric / v_total_questions::numeric) * 100);
  END IF;

  v_passed := v_score_pct >= v_quiz.passing_score_percentage;

  INSERT INTO public.quiz_submissions (quiz_id, student_id, score_percentage, passed, answers, attempt_number)
  VALUES (p_quiz_id, v_student_id, v_score_pct, v_passed, p_answers, v_attempts + 1);

  -- Auto complete lesson progress if passed
  IF v_passed THEN
    PERFORM public.update_lesson_progress(v_quiz.lesson_id, 0, 0, true);
  END IF;

  RETURN jsonb_build_object('score', v_score_pct, 'passed', v_passed, 'attempts', v_attempts + 1);
END;
$$;

-- 5. INDEXES
CREATE INDEX IF NOT EXISTS idx_modules_program ON public.curriculum_modules (program_id);
CREATE INDEX IF NOT EXISTS idx_lessons_module ON public.curriculum_lessons (module_id);
CREATE INDEX IF NOT EXISTS idx_progress_student ON public.lesson_progress (student_id);
