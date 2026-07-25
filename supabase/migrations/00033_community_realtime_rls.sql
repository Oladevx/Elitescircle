-- ============================================================
-- ElitesCircle Migration 00033: Community Realtime & RLS Policies
-- Enables Realtime on discussions/comments, mentor-only announcements,
-- active enrollment write requirement, and departed student read-only history.
-- ============================================================

-- 1. Enable Supabase Realtime publication on discussions and comments
ALTER PUBLICATION supabase_realtime ADD TABLE discussions;
ALTER PUBLICATION supabase_realtime ADD TABLE comments;

-- 2. Drop legacy default policies on discussions and comments if present
DROP POLICY IF EXISTS "discussions: enrolled read" ON discussions;
DROP POLICY IF EXISTS "discussions: enrolled insert" ON discussions;
DROP POLICY IF EXISTS "discussions: author update" ON discussions;
DROP POLICY IF EXISTS "comments: enrolled read" ON comments;
DROP POLICY IF EXISTS "comments: enrolled insert" ON comments;

-- ── DISCUSSIONS POLICIES ────────────────────────────────────

-- RLS Select Policy: Enrolled active/completed students, mentor, admin, or departed historical students
CREATE POLICY "discussions: enrolled or mentor or departed select"
  ON discussions FOR SELECT
  USING (
    deleted_at IS NULL AND (
      -- Program mentor
      EXISTS (
        SELECT 1 FROM programs p
        WHERE p.id = discussions.mentorship_id AND p.mentor_id = auth.uid()
      )
      OR
      -- Admin
      EXISTS (
        SELECT 1 FROM users u
        WHERE u.id = auth.uid() AND u.role_primary = 'admin'
      )
      OR
      -- Enrolled student (active, completed, or cancelled/refunded departed student)
      EXISTS (
        SELECT 1 FROM enrollments e
        WHERE e.program_id = discussions.mentorship_id AND e.student_id = auth.uid()
      )
    )
  );

-- RLS Insert Policy: Enrolled ACTIVE students + Mentor only. Restricts 'announcement' type to mentor only.
CREATE POLICY "discussions: active enrolled or mentor insert"
  ON discussions FOR INSERT
  WITH CHECK (
    -- Must be the post author
    author_id = auth.uid()
    AND (
      -- Case 1: Program mentor can create any type (discussion, testimony, announcement)
      EXISTS (
        SELECT 1 FROM programs p
        WHERE p.id = discussions.mentorship_id AND p.mentor_id = auth.uid()
      )
      OR
      -- Case 2: Active enrolled student can create discussion or testimony ONLY (NOT announcement)
      (
        type IN ('discussion', 'testimony') AND EXISTS (
          SELECT 1 FROM enrollments e
          WHERE e.program_id = discussions.mentorship_id 
            AND e.student_id = auth.uid() 
            AND e.status = 'active'
        )
      )
    )
  );

-- RLS Delete Policy: Post author or program mentor can soft-delete
CREATE POLICY "discussions: author or mentor delete"
  ON discussions FOR UPDATE
  USING (
    author_id = auth.uid() OR EXISTS (
      SELECT 1 FROM programs p
      WHERE p.id = discussions.mentorship_id AND p.mentor_id = auth.uid()
    )
  );

-- ── COMMENTS POLICIES ───────────────────────────────────────

-- RLS Select Policy: Enrolled active/completed students, mentor, or departed historical students
CREATE POLICY "comments: enrolled or mentor or departed select"
  ON comments FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM discussions d
      WHERE d.id = comments.post_id AND (
        EXISTS (
          SELECT 1 FROM programs p WHERE p.id = d.mentorship_id AND p.mentor_id = auth.uid()
        ) OR EXISTS (
          SELECT 1 FROM enrollments e WHERE e.program_id = d.mentorship_id AND e.student_id = auth.uid()
        )
      )
    )
  );

-- RLS Insert Policy: Active enrolled students or mentor only (Departed students blocked)
CREATE POLICY "comments: active enrolled or mentor insert"
  ON comments FOR INSERT
  WITH CHECK (
    author_id = auth.uid() AND EXISTS (
      SELECT 1 FROM discussions d
      WHERE d.id = comments.post_id AND (
        EXISTS (
          SELECT 1 FROM programs p WHERE p.id = d.mentorship_id AND p.mentor_id = auth.uid()
        ) OR EXISTS (
          SELECT 1 FROM enrollments e WHERE e.program_id = d.mentorship_id AND e.student_id = auth.uid() AND e.status = 'active'
        )
      )
    )
  );
