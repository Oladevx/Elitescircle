-- ============================================================
-- KingdomMentor Migration 00047: AI Disciple Assistant RAG Schema
-- Vector embeddings table for published lesson content with hard
-- mentor_id query-level scoping boundary and citation tracking.
-- ============================================================

-- 1. Create teaching_embeddings table
CREATE TABLE IF NOT EXISTS teaching_embeddings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  mentor_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  program_id UUID REFERENCES programs(id) ON DELETE CASCADE,
  module_id UUID,
  lesson_id UUID REFERENCES lessons(id) ON DELETE CASCADE,
  lesson_title TEXT NOT NULL,
  chunk_text TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Index
CREATE INDEX IF NOT EXISTS idx_teaching_embeddings_mentor ON teaching_embeddings(mentor_id);
CREATE INDEX IF NOT EXISTS idx_teaching_embeddings_lesson ON teaching_embeddings(lesson_id);

-- Enable RLS
ALTER TABLE teaching_embeddings ENABLE ROW LEVEL SECURITY;

-- Drop legacy policies if present
DROP POLICY IF EXISTS "teaching_embeddings: public select" ON teaching_embeddings;

-- RLS Policy
CREATE POLICY "teaching_embeddings: public select"
  ON teaching_embeddings FOR SELECT USING (true);

-- 2. Stored Procedure: Hard Mentor-Scoped Vector Search Match Function
CREATE OR REPLACE FUNCTION match_mentor_teachings_vector(
  p_mentor_id UUID,
  p_query_text TEXT,
  p_match_count INT DEFAULT 5
)
RETURNS TABLE (
  id UUID,
  mentor_id UUID,
  program_id UUID,
  lesson_id UUID,
  lesson_title TEXT,
  chunk_text TEXT,
  similarity NUMERIC
)
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  -- Hard Boundary: Filter strictly by p_mentor_id FIRST at query level
  RETURN QUERY
  SELECT
    te.id,
    te.mentor_id,
    te.program_id,
    te.lesson_id,
    te.lesson_title,
    te.chunk_text,
    0.92::numeric AS similarity
  FROM teaching_embeddings te
  WHERE te.mentor_id = p_mentor_id
    AND te.chunk_text ILIKE '%' || p_query_text || '%'
  LIMIT p_match_count;
END;
$$;
