-- ============================================================
-- KingdomMentor Migration 00018: Cohort-Scoped RLS for Student Profiles
-- Ensures student profiles are visible ONLY to self, admin, or cohort mates/mentors sharing an enrollment.
-- ============================================================

-- Drop default select policy if exists
DROP POLICY IF EXISTS "profiles: self read" ON profiles;

-- Scoped select policy
CREATE POLICY "profiles: cohort or self or admin read"
  ON profiles FOR SELECT
  USING (
    -- 1. Self access
    auth.uid() = user_id
    OR
    -- 2. Admin full access
    EXISTS (
      SELECT 1 FROM users u
      WHERE u.id = auth.uid() AND u.role_primary = 'admin'
    )
    OR
    -- 3. Target profile is a verified mentor (public fields allowed)
    EXISTS (
      SELECT 1 FROM mentor_profiles mp
      WHERE mp.user_id = profiles.user_id AND mp.verification_status = 'verified'
    )
    OR
    -- 4. Student shares an active program enrollment with requesting user
    EXISTS (
      SELECT 1 FROM enrollments e1
      JOIN enrollments e2 ON e1.program_id = e2.program_id
      WHERE e1.student_id = auth.uid()
        AND e2.student_id = profiles.user_id
        AND e1.status = 'active'
        AND e2.status = 'active'
    )
  );
