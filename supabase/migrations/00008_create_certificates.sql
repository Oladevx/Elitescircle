-- ============================================================
-- KingdomMentor Migration 00008: Certificates
-- Verifiable completion certificates with unique codes.
-- ============================================================

CREATE TABLE certificates (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  enrollment_id UUID NOT NULL REFERENCES enrollments(id) ON DELETE RESTRICT,
  issued_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  pdf_url TEXT NOT NULL,
  verify_code TEXT UNIQUE NOT NULL
);
