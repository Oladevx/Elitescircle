-- ============================================================
-- KingdomMentor Migration 00031: Student Progress Schema
-- Tracks per-lesson completion, watch percentage, and program progress.
-- ============================================================

-- Create student_progress table
CREATE TABLE IF NOT EXISTS student_progress (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  student_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  lesson_id UUID NOT NULL REFERENCES lessons(id) ON DELETE CASCADE,
  watch_seconds INT NOT NULL DEFAULT 0 CHECK (watch_seconds >= 0),
  watch_percentage INT NOT NULL DEFAULT 0 CHECK (watch_percentage BETWEEN 0 AND 100),
  status TEXT NOT NULL DEFAULT 'not_started' CHECK (status IN ('not_started', 'in_progress', 'completed')),
  completed_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT uq_student_lesson_progress UNIQUE (student_id, lesson_id)
);

-- Indexes for fast query & aggregation
CREATE INDEX IF NOT EXISTS idx_student_progress_student ON student_progress(student_id);
CREATE INDEX IF NOT EXISTS idx_student_progress_lesson ON student_progress(lesson_id);
CREATE INDEX IF NOT EXISTS idx_student_progress_status ON student_progress(student_id, status);

-- Enable RLS
ALTER TABLE student_progress ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if any
DROP POLICY IF EXISTS "student_progress: student manage own" ON student_progress;
DROP POLICY IF EXISTS "student_progress: mentor read program progress" ON student_progress;

-- RLS Policy: Students manage their own progress
CREATE POLICY "student_progress: student manage own"
  ON student_progress FOR ALL
  USING (student_id = auth.uid());

-- RLS Policy: Mentors read program student progress
CREATE POLICY "student_progress: mentor read program progress"
  ON student_progress FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM lessons l
      JOIN modules m ON m.id = l.module_id
      JOIN programs p ON p.id = m.program_id
      WHERE l.id = student_progress.lesson_id AND p.mentor_id = auth.uid()
    )
  );

-- Stored Procedure: Calculate Program Completion Percentage
CREATE OR REPLACE FUNCTION get_program_completion_percentage(
  p_student_id UUID,
  p_program_id UUID
)
RETURNS INT
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_total_lessons INT := 0;
  v_completed_lessons INT := 0;
BEGIN
  -- Count total unarchived lessons in program
  SELECT COUNT(l.id) INTO v_total_lessons
  FROM lessons l
  JOIN modules m ON m.id = l.module_id
  WHERE m.program_id = p_program_id AND m.is_archived = false AND l.is_archived = false;

  IF v_total_lessons = 0 THEN
    RETURN 0;
  END IF;

  -- Count completed unarchived lessons for this student
  SELECT COUNT(sp.id) INTO v_completed_lessons
  FROM student_progress sp
  JOIN lessons l ON l.id = sp.lesson_id
  JOIN modules m ON m.id = l.module_id
  WHERE sp.student_id = p_student_id
    AND m.program_id = p_program_id
    AND sp.status = 'completed'
    AND m.is_archived = false
    AND l.is_archived = false;

  RETURN ROUND((v_completed_lessons::NUMERIC / v_total_lessons::NUMERIC) * 100);
END;
$$;
