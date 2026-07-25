-- ============================================================
-- ElitesCircle Migration 00034: Moderation & Reports Schema
-- Adds pinning, reports table, server-side scoped moderation, and audit logs.
-- ============================================================

-- 1. Add pinning columns to discussions table
ALTER TABLE discussions 
  ADD COLUMN IF NOT EXISTS is_pinned BOOLEAN NOT NULL DEFAULT false,
  ADD COLUMN IF NOT EXISTS pinned_at TIMESTAMPTZ;

CREATE INDEX IF NOT EXISTS idx_discussions_pinned ON discussions(mentorship_id, is_pinned DESC, created_at DESC);

-- 2. Create reports table
CREATE TABLE IF NOT EXISTS reports (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  target_type TEXT NOT NULL CHECK (target_type IN ('discussion', 'comment')),
  target_id UUID NOT NULL,
  reporter_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  reason TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'under_review', 'resolved', 'dismissed')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  resolved_at TIMESTAMPTZ,
  resolved_by UUID REFERENCES users(id) ON DELETE SET NULL,
  resolution_notes TEXT
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_reports_status ON reports(status, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_reports_reporter ON reports(reporter_id);

-- Enable RLS
ALTER TABLE reports ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if any
DROP POLICY IF EXISTS "reports: authenticated insert own" ON reports;
DROP POLICY IF EXISTS "reports: reporter read own" ON reports;
DROP POLICY IF EXISTS "reports: admin full access" ON reports;

-- RLS Policy: Any authenticated user can submit a report
CREATE POLICY "reports: authenticated insert own"
  ON reports FOR INSERT
  WITH CHECK (auth.uid() = reporter_id);

-- RLS Policy: Reporter can view their own reports
CREATE POLICY "reports: reporter read own"
  ON reports FOR SELECT
  USING (auth.uid() = reporter_id);

-- RLS Policy: Admins have full access to view and resolve reports
CREATE POLICY "reports: admin full access"
  ON reports FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM users u
      WHERE u.id = auth.uid() AND u.role_primary = 'admin'
    )
  );

-- 3. Stored Procedure: Scoped Mentor Moderation Atomic (Pin / Unpin / Delete)
CREATE OR REPLACE FUNCTION moderate_post_atomic(
  p_post_id UUID,
  p_action TEXT, -- 'pin', 'unpin', 'delete'
  p_actor_id UUID
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_post RECORD;
  v_is_mentor BOOLEAN := FALSE;
  v_is_admin BOOLEAN := FALSE;
BEGIN
  -- Fetch post and mentorship details
  SELECT d.*, p.mentor_id
  INTO v_post
  FROM discussions d
  JOIN programs p ON p.id = d.mentorship_id
  WHERE d.id = p_post_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'POST_NOT_FOUND' USING HINT = 'Discussion post does not exist';
  END IF;

  -- Verify actor authorization
  IF v_post.mentor_id = p_actor_id THEN
    v_is_mentor := TRUE;
  END IF;

  IF EXISTS (SELECT 1 FROM users WHERE id = p_actor_id AND role_primary = 'admin') THEN
    v_is_admin := TRUE;
  END IF;

  -- Scoped Ownership Check: Mentor CANNOT moderate another mentor's program posts
  IF NOT v_is_mentor AND NOT v_is_admin AND v_post.author_id <> p_actor_id THEN
    RAISE EXCEPTION 'UNAUTHORIZED_MODERATION' USING HINT = 'Mentors can only moderate posts in their own programs';
  END IF;

  -- Perform moderation action
  IF p_action = 'pin' THEN
    UPDATE discussions SET is_pinned = true, pinned_at = NOW() WHERE id = p_post_id;
  ELSIF p_action = 'unpin' THEN
    UPDATE discussions SET is_pinned = false, pinned_at = NULL WHERE id = p_post_id;
  ELSIF p_action = 'delete' THEN
    UPDATE discussions SET deleted_at = NOW() WHERE id = p_post_id;
  ELSE
    RAISE EXCEPTION 'INVALID_ACTION' USING HINT = 'Action must be pin, unpin, or delete';
  END IF;

  -- Log action to audit_logs table
  INSERT INTO audit_logs (actor_id, action, target_type, target_id, metadata)
  VALUES (
    p_actor_id,
    UPPER('MODERATE_POST_' || p_action),
    'discussions',
    p_post_id,
    jsonb_build_object(
      'action', p_action,
      'mentorshipId', v_post.mentorship_id,
      'isMentor', v_is_mentor,
      'isAdmin', v_is_admin
    )
  );

  RETURN jsonb_build_object(
    'postId', p_post_id,
    'action', p_action,
    'actorId', p_actor_id,
    'status', 'success'
  );
END;
$$;
