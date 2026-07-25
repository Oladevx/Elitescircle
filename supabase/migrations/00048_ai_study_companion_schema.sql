-- ============================================================
-- KingdomMentor Migration 00048: AI Study Companion Schema
-- Pre-generated study materials cache table storing lesson summaries,
-- interactive flashcards, and quizzes with mentor-scoped alignment.
-- ============================================================

-- 1. Create lesson_study_materials table
CREATE TABLE IF NOT EXISTS lesson_study_materials (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  mentor_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  program_id UUID REFERENCES programs(id) ON DELETE CASCADE,
  lesson_id UUID NOT NULL UNIQUE REFERENCES lessons(id) ON DELETE CASCADE,
  summary_text TEXT NOT NULL,
  flashcards JSONB NOT NULL DEFAULT '[]'::jsonb,
  quiz_questions JSONB NOT NULL DEFAULT '[]'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Index
CREATE INDEX IF NOT EXISTS idx_study_materials_lesson ON lesson_study_materials(lesson_id);
CREATE INDEX IF NOT EXISTS idx_study_materials_mentor ON lesson_study_materials(mentor_id);

-- Enable RLS
ALTER TABLE lesson_study_materials ENABLE ROW LEVEL SECURITY;

-- Drop legacy policies if present
DROP POLICY IF EXISTS "lesson_study_materials: public select" ON lesson_study_materials;

-- RLS Policy
CREATE POLICY "lesson_study_materials: public select"
  ON lesson_study_materials FOR SELECT USING (true);
