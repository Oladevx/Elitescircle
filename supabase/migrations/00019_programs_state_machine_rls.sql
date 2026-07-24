-- ============================================================
-- KingdomMentor Migration 00019: Programs RLS Policies
-- Enables RLS policies for program creation, management, and public discovery.
-- ============================================================

-- Drop default RLS policies on programs if present
DROP POLICY IF EXISTS "programs: mentor read write own" ON programs;
DROP POLICY IF EXISTS "programs: public read published" ON programs;

-- Policy 1: Mentor full access on own programs
CREATE POLICY "programs: mentor read write own"
  ON programs FOR ALL
  USING (auth.uid() = mentor_id)
  WITH CHECK (auth.uid() = mentor_id);

-- Policy 2: Public & Students read published programs only
CREATE POLICY "programs: public read published"
  ON programs FOR SELECT
  USING (status = 'published' AND deleted_at IS NULL);

-- Policy 3: Admin full access
CREATE POLICY "programs: admin full access"
  ON programs FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM users u
      WHERE u.id = auth.uid() AND u.role_primary = 'admin'
    )
  );
