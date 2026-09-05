-- ============================================================
-- KingdomMentor Migration 00059: Session Recording Persistence Schema
-- Recording opt-in state, processing status, R2 artifact keys, and
-- failure tracking for live session recordings (api session-recording module).
-- ============================================================

-- 1. Create session_recordings table
CREATE TABLE IF NOT EXISTS session_recordings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  session_id UUID NOT NULL REFERENCES live_sessions(id) ON DELETE CASCADE,
  host_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  is_recording_enabled BOOLEAN NOT NULL DEFAULT true,
  recording_status TEXT NOT NULL DEFAULT 'recording' CHECK (recording_status IN ('recording', 'ready', 'failed')),
  recording_r2_key TEXT,
  recording_duration_seconds INT,
  recording_failure_reason TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT unique_session_recording UNIQUE (session_id)
);

-- Index
CREATE INDEX IF NOT EXISTS idx_session_recordings_session ON session_recordings(session_id, recording_status);

-- 2. Persist student display name captured at review submission time
ALTER TABLE reviews
  ADD COLUMN IF NOT EXISTS student_name TEXT;

-- Enable RLS
ALTER TABLE session_recordings ENABLE ROW LEVEL SECURITY;

-- Drop legacy policies if present
DROP POLICY IF EXISTS "session_recordings: participant select" ON session_recordings;
DROP POLICY IF EXISTS "session_recordings: host manage" ON session_recordings;

-- RLS Policy: Participant Select (Host, admin, or actively enrolled student)
CREATE POLICY "session_recordings: participant select"
  ON session_recordings FOR SELECT
  USING (
    host_id = auth.uid()
    OR EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role_primary = 'admin')
    OR EXISTS (
      SELECT 1 FROM live_sessions ls
      JOIN enrollments e ON e.program_id = ls.mentorship_id
      WHERE ls.id = session_recordings.session_id
        AND e.student_id = auth.uid()
        AND e.status = 'active'
    )
  );

-- RLS Policy: Host Manage (Host mentor or Admin)
CREATE POLICY "session_recordings: host manage"
  ON session_recordings FOR ALL
  USING (
    host_id = auth.uid()
    OR EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role_primary = 'admin')
  );
