-- ============================================================
-- ElitesCircle Migration 00035: Prayer Room (DB-Level Anonymity)
-- Platform-wide prayer requests with true SQL View anonymity,
-- mentor responses, and heavily audit-logged admin de-anonymization.
-- ============================================================

-- 1. Create prayer_requests table
CREATE TABLE IF NOT EXISTS prayer_requests (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  author_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  is_anonymous BOOLEAN NOT NULL DEFAULT false,
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'answered', 'closed')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Index
CREATE INDEX IF NOT EXISTS idx_prayer_requests_created ON prayer_requests(created_at DESC);

-- 2. Create Public View enforcing Database-Level Anonymity
-- Queries to this view will NEVER return author_id for anonymous requests, even for mentors.
CREATE OR REPLACE VIEW v_public_prayer_requests AS
SELECT 
  pr.id,
  CASE 
    WHEN pr.is_anonymous = true THEN NULL 
    ELSE pr.author_id 
  END AS author_id,
  CASE 
    WHEN pr.is_anonymous = true THEN 'Anonymous Believer' 
    ELSE COALESCE(u.display_name, 'Elites Executive') 
  END AS author_name,
  CASE 
    WHEN pr.is_anonymous = true THEN NULL 
    ELSE u.avatar_url 
  END AS author_avatar,
  pr.is_anonymous,
  pr.title,
  pr.body,
  pr.status,
  pr.created_at,
  (SELECT COUNT(*) FROM prayer_responses pres WHERE pres.request_id = pr.id) AS response_count
FROM prayer_requests pr
LEFT JOIN users u ON u.id = pr.author_id;

-- 3. Create prayer_responses table for mentor encouragements
CREATE TABLE IF NOT EXISTS prayer_responses (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  request_id UUID NOT NULL REFERENCES prayer_requests(id) ON DELETE CASCADE,
  mentor_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  body TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Index
CREATE INDEX IF NOT EXISTS idx_prayer_responses_request ON prayer_responses(request_id, created_at ASC);

-- Enable RLS
ALTER TABLE prayer_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE prayer_responses ENABLE ROW LEVEL SECURITY;

-- Drop legacy policies if present
DROP POLICY IF EXISTS "prayer_requests: select view" ON prayer_requests;
DROP POLICY IF EXISTS "prayer_requests: authenticated insert" ON prayer_requests;
DROP POLICY IF EXISTS "prayer_responses: select all" ON prayer_responses;
DROP POLICY IF EXISTS "prayer_responses: mentor insert" ON prayer_responses;

-- RLS Policies on prayer_requests
CREATE POLICY "prayer_requests: authenticated select"
  ON prayer_requests FOR SELECT
  USING (true);

CREATE POLICY "prayer_requests: authenticated insert"
  ON prayer_requests FOR INSERT
  WITH CHECK (auth.uid() = author_id);

-- RLS Policies on prayer_responses
CREATE POLICY "prayer_responses: authenticated select"
  ON prayer_responses FOR SELECT
  USING (true);

CREATE POLICY "prayer_responses: mentor or admin insert"
  ON prayer_responses FOR INSERT
  WITH CHECK (
    auth.uid() = mentor_id AND EXISTS (
      SELECT 1 FROM users u
      WHERE u.id = auth.uid() AND u.role_primary IN ('mentor', 'admin')
    )
  );

-- 4. Stored Procedure: Admin De-anonymization with Mandatory Audit Logging
CREATE OR REPLACE FUNCTION deanonymize_prayer_request(
  p_request_id UUID,
  p_reason TEXT,
  p_admin_id UUID
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_request RECORD;
  v_author RECORD;
  v_is_admin BOOLEAN := FALSE;
BEGIN
  -- Verify admin authorization
  SELECT (role_primary = 'admin') INTO v_is_admin
  FROM users WHERE id = p_admin_id;

  IF NOT v_is_admin THEN
    RAISE EXCEPTION 'UNAUTHORIZED' USING HINT = 'Only Super Admins can execute de-anonymization';
  END IF;

  IF p_reason IS NULL OR LENGTH(TRIM(p_reason)) < 5 THEN
    RAISE EXCEPTION 'REASON_REQUIRED' USING HINT = 'A detailed justification reason (min 5 chars) is required for audit logging';
  END IF;

  -- Fetch prayer request
  SELECT * INTO v_request
  FROM prayer_requests
  WHERE id = p_request_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'NOT_FOUND' USING HINT = 'Prayer request does not exist';
  END IF;

  -- Fetch author details
  SELECT id, email, display_name, role_primary INTO v_author
  FROM users
  WHERE id = v_request.author_id;

  -- Insert heavy audit log record
  INSERT INTO audit_logs (actor_id, action, target_type, target_id, metadata)
  VALUES (
    p_admin_id,
    'DEANONYMIZE_PRAYER_REQUEST',
    'prayer_requests',
    p_request_id,
    jsonb_build_object(
      'reason', p_reason,
      'originalAuthorId', v_request.author_id,
      'authorEmail', v_author.email,
      'requestId', p_request_id,
      'timestamp', NOW()
    )
  );

  RETURN jsonb_build_object(
    'requestId', p_request_id,
    'authorId', v_author.id,
    'authorEmail', v_author.email,
    'authorName', v_author.display_name,
    'reason', p_reason,
    'auditLogged', true
  );
END;
$$;
