-- ============================================================
-- ElitesCircle Migration 00054: Contact inquiries
-- ============================================================

CREATE TABLE IF NOT EXISTS public.contact_inquiries (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL CHECK (char_length(name) BETWEEN 1 AND 120),
  email TEXT NOT NULL CHECK (char_length(email) BETWEEN 3 AND 160),
  message TEXT NOT NULL DEFAULT '' CHECK (char_length(message) <= 2000),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_contact_inquiries_created_at
  ON public.contact_inquiries(created_at DESC);

ALTER TABLE public.contact_inquiries ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "contact inquiries: service role insert"
  ON public.contact_inquiries;

CREATE POLICY "contact inquiries: service role insert"
  ON public.contact_inquiries
  FOR INSERT TO service_role
  WITH CHECK (true);
