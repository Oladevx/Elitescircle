-- ============================================================
-- KingdomMentor Migration 00062: Contact Inquiries
-- Public marketing-site contact form submissions. Previously only
-- present in master_schema.sql; promoted to a numbered migration so
-- a fresh migrations-based deploy has the table.
-- ============================================================

CREATE TABLE IF NOT EXISTS contact_inquiries (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  email TEXT NOT NULL,
  message TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_contact_inquiries_created_at
  ON contact_inquiries(created_at DESC);

-- Enable RLS: anonymous visitors submit via the API (service role);
-- only admins may read submissions.
ALTER TABLE contact_inquiries ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "contact_inquiries: admin read" ON contact_inquiries;

CREATE POLICY "contact_inquiries: admin read"
  ON contact_inquiries FOR SELECT
  USING (
    EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role_primary = 'admin')
  );
