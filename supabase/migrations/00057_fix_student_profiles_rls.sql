-- ============================================================
-- ElitesCircle Migration 00057: Secure Scoped RLS for student_profiles
-- Drops open public read and restricts reading student_profiles to:
-- 1. Self (auth.uid() = id)
-- 2. Administrators (via JWT app_metadata / user_metadata)
-- 3. Program Mentors who shepherd this student
-- 4. Fellow students in the same active cohort
-- ============================================================

-- Drop old policies
DROP POLICY IF EXISTS "Student profiles are viewable by authenticated users" ON public.student_profiles;
DROP POLICY IF EXISTS "student_profiles: select" ON public.student_profiles;
DROP POLICY IF EXISTS "student_profiles: cohort, mentor, admin or self read" ON public.student_profiles;

-- Create cohort and self-scoped select policy
CREATE POLICY "student_profiles: cohort, mentor, admin or self read"
  ON public.student_profiles FOR SELECT
  USING (
    -- 1. Self access
    auth.uid() = id
    OR
    -- 2. Admin access (evaluated securely directly from JWT token - zero table dependencies)
    (auth.jwt() -> 'app_metadata' ->> 'role' = 'admin')
    OR
    (auth.jwt() -> 'user_metadata' ->> 'role_primary' = 'admin')
    OR
    (auth.jwt() -> 'user_metadata' ->> 'role' = 'admin')
    OR
    -- 3. Mentor access (student is enrolled in mentor's program)
    EXISTS (
      SELECT 1 FROM public.enrollments e
      JOIN public.programs p ON p.id = e.program_id
      WHERE e.student_id = public.student_profiles.id
        AND p.mentor_id = auth.uid()
        AND e.status = 'active'
    )
    OR
    -- 4. Shared cohort peers
    EXISTS (
      SELECT 1 FROM public.enrollments e1
      JOIN public.enrollments e2 ON e1.program_id = e2.program_id
      WHERE e1.student_id = auth.uid()
        AND e2.student_id = public.student_profiles.id
        AND e1.status = 'active'
        AND e2.status = 'active'
    )
  );
