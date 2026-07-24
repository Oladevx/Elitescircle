-- ============================================================
-- KingdomMentor Migration 00028: Media Assets Schema (Cloudflare R2 Direct Uploads)
-- Tracks file upload metadata, R2 storage keys, upload status, and access control.
-- ============================================================

CREATE TABLE IF NOT EXISTS media_assets (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  mentor_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  lesson_id UUID REFERENCES lessons(id) ON DELETE SET NULL,
  file_name TEXT NOT NULL,
  file_key TEXT NOT NULL UNIQUE,
  mime_type TEXT NOT NULL,
  size_bytes BIGINT NOT NULL CHECK (size_bytes > 0),
  status TEXT NOT NULL DEFAULT 'pending_upload' CHECK (status IN ('pending_upload', 'uploaded', 'orphaned')),
  is_paid_content BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_media_assets_mentor ON media_assets(mentor_id);
CREATE INDEX IF NOT EXISTS idx_media_assets_lesson ON media_assets(lesson_id);
CREATE INDEX IF NOT EXISTS idx_media_assets_status ON media_assets(status, created_at);

-- Enable RLS
ALTER TABLE media_assets ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if any
DROP POLICY IF EXISTS "media_assets: mentor full access" ON media_assets;
DROP POLICY IF EXISTS "media_assets: enrolled student read" ON media_assets;

-- RLS Policy: Mentors manage their own assets
CREATE POLICY "media_assets: mentor full access"
  ON media_assets FOR ALL
  USING (mentor_id = auth.uid());

-- RLS Policy: Students can view uploaded media assets for enrolled active programs
CREATE POLICY "media_assets: enrolled student read"
  ON media_assets FOR SELECT
  USING (
    status = 'uploaded' AND (
      lesson_id IS NULL OR EXISTS (
        SELECT 1 FROM lessons l
        JOIN modules m ON m.id = l.module_id
        JOIN enrollments e ON e.program_id = m.program_id
        WHERE l.id = media_assets.lesson_id AND e.student_id = auth.uid() AND e.status = 'active'
      )
    )
  );
