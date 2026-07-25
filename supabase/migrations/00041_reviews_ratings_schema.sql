-- ============================================================
-- KingdomMentor Migration 00041: Reviews & Mentor Ratings Schema
-- Student program reviews, server-side engagement eligibility,
-- rating aggregation for mentor public profiles, and Loop 26 moderation protection.
-- ============================================================

-- 1. Create reviews table
CREATE TABLE IF NOT EXISTS reviews (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  program_id UUID NOT NULL REFERENCES programs(id) ON DELETE CASCADE,
  student_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  mentor_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  rating INT NOT NULL CHECK (rating BETWEEN 1 AND 5),
  comment TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT unique_student_program_review UNIQUE (program_id, student_id)
);

-- Index
CREATE INDEX IF NOT EXISTS idx_reviews_program ON reviews(program_id);
CREATE INDEX IF NOT EXISTS idx_reviews_mentor ON reviews(mentor_id);
CREATE INDEX IF NOT EXISTS idx_reviews_student ON reviews(student_id);

-- 2. Add rating columns to users table
ALTER TABLE users 
  ADD COLUMN IF NOT EXISTS avg_rating NUMERIC(3,2) NOT NULL DEFAULT 5.00,
  ADD COLUMN IF NOT EXISTS review_count INT NOT NULL DEFAULT 0;

-- Enable RLS
ALTER TABLE reviews ENABLE ROW LEVEL SECURITY;

-- Drop legacy policies if present
DROP POLICY IF EXISTS "reviews: public select" ON reviews;
DROP POLICY IF EXISTS "reviews: student insert" ON reviews;
DROP POLICY IF EXISTS "reviews: student update" ON reviews;

-- RLS Policies
CREATE POLICY "reviews: public select"
  ON reviews FOR SELECT USING (true);

CREATE POLICY "reviews: student insert"
  ON reviews FOR INSERT WITH CHECK (auth.uid() = student_id);

CREATE POLICY "reviews: student update"
  ON reviews FOR UPDATE USING (auth.uid() = student_id);

-- Explicitly NO DELETE policy for mentors — review removal only via Loop 26 admin moderation path!

-- 3. Stored Procedure: Recalculate Mentor Aggregate Rating
CREATE OR REPLACE FUNCTION recalculate_mentor_rating_atomic(p_mentor_id UUID)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_avg NUMERIC(3,2);
  v_count INT;
BEGIN
  SELECT COALESCE(ROUND(AVG(rating)::numeric, 2), 5.00), COUNT(*)
  INTO v_avg, v_count
  FROM reviews
  WHERE mentor_id = p_mentor_id;

  UPDATE users
  SET avg_rating = v_avg,
      review_count = v_count
  WHERE id = p_mentor_id;
END;
$$;
