-- ============================================================
-- KingdomMentor Migration 00030: Quizzes & Auto-Grading Schema
-- Adds quizzes, quiz_attempts, autosave answers JSONB, and RLS policies.
-- ============================================================

-- Create quizzes table
CREATE TABLE IF NOT EXISTS quizzes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  lesson_id UUID NOT NULL REFERENCES lessons(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  questions JSONB NOT NULL DEFAULT '[]'::jsonb,
  pass_percentage INT NOT NULL DEFAULT 70 CHECK (pass_percentage BETWEEN 1 AND 100),
  max_attempts INT NOT NULL DEFAULT 0 CHECK (max_attempts >= 0), -- 0 = unlimited
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Create quiz_attempts table
CREATE TABLE IF NOT EXISTS quiz_attempts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  quiz_id UUID NOT NULL REFERENCES quizzes(id) ON DELETE CASCADE,
  student_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  attempt_number INT NOT NULL DEFAULT 1 CHECK (attempt_number >= 1),
  answers JSONB NOT NULL DEFAULT '{}'::jsonb, -- map of question_id -> option_index
  score_percentage INT CHECK (score_percentage BETWEEN 0 AND 100),
  passed BOOLEAN,
  status TEXT NOT NULL DEFAULT 'in_progress' CHECK (status IN ('in_progress', 'submitted', 'abandoned')),
  submitted_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT uq_quiz_student_attempt UNIQUE (quiz_id, student_id, attempt_number)
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_quizzes_lesson ON quizzes(lesson_id);
CREATE INDEX IF NOT EXISTS idx_quiz_attempts_quiz_student ON quiz_attempts(quiz_id, student_id, attempt_number DESC);

-- Enable RLS
ALTER TABLE quizzes ENABLE ROW LEVEL SECURITY;
ALTER TABLE quiz_attempts ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if any
DROP POLICY IF EXISTS "quizzes: mentor manage own" ON quizzes;
DROP POLICY IF EXISTS "quizzes: student read enrolled" ON quizzes;
DROP POLICY IF EXISTS "quiz_attempts: student manage own" ON quiz_attempts;
DROP POLICY IF EXISTS "quiz_attempts: mentor read program attempts" ON quiz_attempts;

-- RLS Policy: Mentors manage quizzes for their lessons
CREATE POLICY "quizzes: mentor manage own"
  ON quizzes FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM lessons l
      JOIN modules m ON m.id = l.module_id
      JOIN programs p ON p.id = m.program_id
      WHERE l.id = quizzes.lesson_id AND p.mentor_id = auth.uid()
    )
  );

-- RLS Policy: Students read quizzes for enrolled active programs
CREATE POLICY "quizzes: student read enrolled"
  ON quizzes FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM lessons l
      JOIN modules m ON m.id = l.module_id
      JOIN enrollments e ON e.program_id = m.program_id
      WHERE l.id = quizzes.lesson_id AND e.student_id = auth.uid() AND e.status = 'active'
    ) OR EXISTS (
      SELECT 1 FROM lessons l
      JOIN modules m ON m.id = l.module_id
      JOIN programs p ON p.id = m.program_id
      WHERE l.id = quizzes.lesson_id AND p.mentor_id = auth.uid()
    )
  );

-- RLS Policy: Students manage their own attempts
CREATE POLICY "quiz_attempts: student manage own"
  ON quiz_attempts FOR ALL
  USING (student_id = auth.uid());

-- RLS Policy: Mentors read program quiz attempts
CREATE POLICY "quiz_attempts: mentor read program attempts"
  ON quiz_attempts FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM quizzes q
      JOIN lessons l ON l.id = q.lesson_id
      JOIN modules m ON m.id = l.module_id
      JOIN programs p ON p.id = m.program_id
      WHERE q.id = quiz_attempts.quiz_id AND p.mentor_id = auth.uid()
    )
  );
