-- ============================================================
-- KingdomMentor Migration 00027: Curriculum Modules & Lessons Schema
-- Adds modules and lessons tables, contiguous reordering, and safe deletion.
-- ============================================================

-- Create modules table
CREATE TABLE IF NOT EXISTS modules (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  program_id UUID NOT NULL REFERENCES programs(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  description TEXT,
  order_index INT NOT NULL DEFAULT 0,
  is_archived BOOLEAN NOT NULL DEFAULT false,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Create lessons table
CREATE TABLE IF NOT EXISTS lessons (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  module_id UUID NOT NULL REFERENCES modules(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  description TEXT,
  content_type TEXT NOT NULL CHECK (content_type IN ('video', 'audio', 'pdf', 'slides', 'quiz', 'assignment')),
  order_index INT NOT NULL DEFAULT 0,
  drip_available_at TIMESTAMPTZ,
  duration_seconds INT NOT NULL DEFAULT 0 CHECK (duration_seconds >= 0),
  is_archived BOOLEAN NOT NULL DEFAULT false,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Indexes for fast contiguous query & ordering
CREATE INDEX IF NOT EXISTS idx_modules_program_order ON modules(program_id, order_index);
CREATE INDEX IF NOT EXISTS idx_lessons_module_order ON lessons(module_id, order_index);

-- Enable RLS
ALTER TABLE modules ENABLE ROW LEVEL SECURITY;
ALTER TABLE lessons ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if any
DROP POLICY IF EXISTS "modules: mentor manage own" ON modules;
DROP POLICY IF EXISTS "modules: student read program modules" ON modules;
DROP POLICY IF EXISTS "lessons: mentor manage own" ON lessons;
DROP POLICY IF EXISTS "lessons: student read program lessons" ON lessons;

-- RLS Policy: Mentors can manage modules for their own programs
CREATE POLICY "modules: mentor manage own"
  ON modules FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM programs p
      WHERE p.id = modules.program_id AND p.mentor_id = auth.uid()
    )
  );

-- RLS Policy: Students can view unarchived modules for enrolled programs
CREATE POLICY "modules: student read program modules"
  ON modules FOR SELECT
  USING (
    is_archived = false AND (
      EXISTS (
        SELECT 1 FROM enrollments e
        WHERE e.program_id = modules.program_id AND e.student_id = auth.uid() AND e.status = 'active'
      ) OR EXISTS (
        SELECT 1 FROM programs p WHERE p.id = modules.program_id AND p.mentor_id = auth.uid()
      )
    )
  );

-- RLS Policy: Mentors can manage lessons
CREATE POLICY "lessons: mentor manage own"
  ON lessons FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM modules m
      JOIN programs p ON p.id = m.program_id
      WHERE m.id = lessons.module_id AND p.mentor_id = auth.uid()
    )
  );

-- RLS Policy: Students can view unarchived lessons
CREATE POLICY "lessons: student read program lessons"
  ON lessons FOR SELECT
  USING (
    is_archived = false AND (
      EXISTS (
        SELECT 1 FROM modules m
        JOIN enrollments e ON e.program_id = m.program_id
        WHERE m.id = lessons.module_id AND e.student_id = auth.uid() AND e.status = 'active'
      ) OR EXISTS (
        SELECT 1 FROM modules m
        JOIN programs p ON p.id = m.program_id
        WHERE m.id = lessons.module_id AND p.mentor_id = auth.uid()
      )
    )
  );

-- Stored Procedure: Atomic Module Contiguous Reordering
CREATE OR REPLACE FUNCTION reorder_modules_atomic(
  p_program_id UUID,
  p_module_ids UUID[]
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_id UUID;
  v_idx INT := 0;
BEGIN
  FOREACH v_id IN ARRAY p_module_ids LOOP
    UPDATE modules
    SET order_index = v_idx,
        updated_at = NOW()
    WHERE id = v_id AND program_id = p_program_id;
    v_idx := v_idx + 1;
  END LOOP;
END;
$$;

-- Stored Procedure: Atomic Lesson Contiguous Reordering
CREATE OR REPLACE FUNCTION reorder_lessons_atomic(
  p_module_id UUID,
  p_lesson_ids UUID[]
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_id UUID;
  v_idx INT := 0;
BEGIN
  FOREACH v_id IN ARRAY p_lesson_ids LOOP
    UPDATE lessons
    SET order_index = v_idx,
        updated_at = NOW()
    WHERE id = v_id AND module_id = p_module_id;
    v_idx := v_idx + 1;
  END LOOP;
END;
$$;

-- Stored Procedure: Safe Module Deletion with Soft-Archive Fallback
CREATE OR REPLACE FUNCTION delete_module_safe(
  p_module_id UUID
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_has_progress BOOLEAN := FALSE;
BEGIN
  -- Check if student progress table exists and has progress recorded for this module's lessons
  IF EXISTS (
    SELECT 1 FROM information_schema.tables WHERE table_name = 'student_progress'
  ) THEN
    EXECUTE '
      SELECT EXISTS (
        SELECT 1 FROM student_progress sp
        JOIN lessons l ON l.id = sp.lesson_id
        WHERE l.module_id = $1
      )'
    INTO v_has_progress
    USING p_module_id;
  END IF;

  IF v_has_progress THEN
    -- Soft-archive module and lessons
    UPDATE modules SET is_archived = true, updated_at = NOW() WHERE id = p_module_id;
    UPDATE lessons SET is_archived = true, updated_at = NOW() WHERE module_id = p_module_id;
    RETURN jsonb_build_object('action', 'archived', 'message', 'Module and lessons soft-archived to protect recorded student progress');
  ELSE
    -- Hard-delete module (cascade deletes lessons)
    DELETE FROM modules WHERE id = p_module_id;
    RETURN jsonb_build_object('action', 'deleted', 'message', 'Module permanently deleted');
  END IF;
END;
$$;
