-- ============================================================
-- KingdomMentor Migration 00032: Certificates Schema
-- Adds certificates table, unique verify_code index, and public verification RLS.
-- ============================================================

-- Create certificates table
CREATE TABLE IF NOT EXISTS certificates (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  student_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  program_id UUID NOT NULL REFERENCES programs(id) ON DELETE CASCADE,
  verify_code TEXT NOT NULL UNIQUE,
  pdf_asset_id UUID REFERENCES media_assets(id) ON DELETE SET NULL,
  pdf_url TEXT NOT NULL,
  student_name TEXT NOT NULL,
  mentor_name TEXT NOT NULL,
  program_title TEXT NOT NULL,
  issued_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT uq_student_program_certificate UNIQUE (student_id, program_id)
);

-- Unique index for fast public verification lookup
CREATE UNIQUE INDEX IF NOT EXISTS idx_certificates_verify_code ON certificates(verify_code);
CREATE INDEX IF NOT EXISTS idx_certificates_student ON certificates(student_id);

-- Enable RLS
ALTER TABLE certificates ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if any
DROP POLICY IF EXISTS "certificates: student read own" ON certificates;
DROP POLICY IF EXISTS "certificates: public unauthenticated read" ON certificates;

-- RLS Policy: Students can view their own certificates
CREATE POLICY "certificates: student read own"
  ON certificates FOR SELECT
  USING (student_id = auth.uid());

-- RLS Policy: Public unauthenticated verification lookup by verify_code
CREATE POLICY "certificates: public unauthenticated read"
  ON certificates FOR SELECT
  USING (true);
