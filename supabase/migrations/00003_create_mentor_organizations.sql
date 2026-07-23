-- ============================================================
-- KingdomMentor Migration 00003: Mentor Profiles and Organizations
-- Stores verification workflows and organization ownership.
-- ============================================================

CREATE TABLE mentor_profiles (
  user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  ministry_name TEXT,
  testimonies TEXT,
  social_links JSONB DEFAULT '{}'::jsonb,
  verification_status verification_status NOT NULL DEFAULT 'pending',
  verified_at TIMESTAMPTZ
);

CREATE TABLE organizations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  type org_type NOT NULL DEFAULT 'ministry',
  owner_id UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
