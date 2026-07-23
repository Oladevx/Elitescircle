-- ============================================================
-- KingdomMentor Migration 00017: Mentor Verification & Program Publishing Gate
-- Adds rejection_reason, slugs, user suspension flag, and DB-level gate for paid publishing.
-- ============================================================

-- Add rejection_reason to mentor_profiles
ALTER TABLE mentor_profiles
  ADD COLUMN IF NOT EXISTS rejection_reason TEXT;

-- Add slug to profiles for SEO clean URLs
ALTER TABLE profiles
  ADD COLUMN IF NOT EXISTS slug TEXT UNIQUE;

-- Add slug to programs for SEO clean URLs
ALTER TABLE programs
  ADD COLUMN IF NOT EXISTS slug TEXT UNIQUE;

-- Add is_suspended to users for admin user management
ALTER TABLE users
  ADD COLUMN IF NOT EXISTS is_suspended BOOLEAN NOT NULL DEFAULT false;

-- Create index on slugs
CREATE INDEX IF NOT EXISTS profiles_slug_idx ON profiles(slug);
CREATE INDEX IF NOT EXISTS programs_slug_idx ON programs(slug);
CREATE INDEX IF NOT EXISTS users_is_suspended_idx ON users(is_suspended);

-- ── DB Trigger Function: Block Paid Program Publishing for Unverified Mentors ──────
CREATE OR REPLACE FUNCTION check_paid_program_publishing()
RETURNS TRIGGER AS $$
DECLARE
  m_status verification_status;
BEGIN
  IF NEW.status = 'published' AND NEW.price_cents > 0 THEN
    SELECT verification_status INTO m_status
    FROM mentor_profiles
    WHERE user_id = NEW.mentor_id;

    IF m_status IS NULL OR m_status != 'verified' THEN
      RAISE EXCEPTION 'Unverified mentors cannot publish paid programs. Only verified mentors can publish programs with price > 0.';
    END IF;
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_paid_program_publishing
  BEFORE INSERT OR UPDATE ON programs
  FOR EACH ROW
  EXECUTE FUNCTION check_paid_program_publishing();
