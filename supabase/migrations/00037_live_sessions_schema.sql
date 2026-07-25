-- ============================================================
-- KingdomMentor Migration 00037: Live Sessions Schema (Jitsi Video)
-- In-app hosted video sessions, unguessable room generation,
-- server-side access gating, and emergency Zoom/Meet override.
-- ============================================================

-- 1. Create live_sessions table
CREATE TABLE IF NOT EXISTS live_sessions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  mentorship_id UUID REFERENCES programs(id) ON DELETE SET NULL,
  booking_id UUID REFERENCES bookings(id) ON DELETE SET NULL,
  host_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  room_name TEXT UNIQUE NOT NULL,
  server_url TEXT NOT NULL DEFAULT 'https://meet.jit.si',
  status TEXT NOT NULL DEFAULT 'scheduled' CHECK (status IN ('scheduled', 'live', 'ended')),
  scheduled_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  started_at TIMESTAMPTZ,
  ended_at TIMESTAMPTZ,
  override_url TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Index
CREATE INDEX IF NOT EXISTS idx_live_sessions_status ON live_sessions(status, scheduled_at ASC);
CREATE INDEX IF NOT EXISTS idx_live_sessions_mentorship ON live_sessions(mentorship_id);

-- Enable RLS
ALTER TABLE live_sessions ENABLE ROW LEVEL SECURITY;

-- Drop legacy policies if present
DROP POLICY IF EXISTS "live_sessions: participant select" ON live_sessions;
DROP POLICY IF EXISTS "live_sessions: host manage" ON live_sessions;

-- RLS Policy: Participant Select (Enrolled student, booking participant, mentor, or admin)
CREATE POLICY "live_sessions: participant select"
  ON live_sessions FOR SELECT
  USING (
    host_id = auth.uid()
    OR EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role_primary = 'admin')
    OR (
      mentorship_id IS NOT NULL AND EXISTS (
        SELECT 1 FROM enrollments e
        WHERE e.program_id = live_sessions.mentorship_id 
          AND e.student_id = auth.uid() 
          AND e.status = 'active'
      )
    )
    OR (
      booking_id IS NOT NULL AND EXISTS (
        SELECT 1 FROM bookings b
        WHERE b.id = live_sessions.booking_id 
          AND b.student_id = auth.uid() 
          AND b.status = 'confirmed'
      )
    )
  );

-- RLS Policy: Host Manage (Host mentor or Admin)
CREATE POLICY "live_sessions: host manage"
  ON live_sessions FOR ALL
  USING (
    host_id = auth.uid()
    OR EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role_primary = 'admin')
  );

-- Function: Generate unguessable room name token
CREATE OR REPLACE FUNCTION generate_unguessable_room_name(p_prefix TEXT)
RETURNS TEXT
LANGUAGE plpgsql
AS $$
BEGIN
  RETURN 'km-live-' || COALESCE(p_prefix, 'session') || '-' || gen_random_uuid();
END;
$$;
