-- ============================================================
-- KingdomMentor Migration 00061: 1-on-1 Audio Calls Schema
-- Mentor <-> mentee voice calls (LiveKit audio-only), DB-backed
-- signaling state machine: ringing -> accepted/declined -> ended/missed.
-- ============================================================

CREATE TABLE IF NOT EXISTS calls (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  room_name TEXT UNIQUE NOT NULL,
  caller_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  callee_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  status TEXT NOT NULL DEFAULT 'ringing'
    CHECK (status IN ('ringing', 'accepted', 'declined', 'ended', 'missed')),
  started_at TIMESTAMPTZ,
  answered_at TIMESTAMPTZ,
  ended_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT calls_no_self_call CHECK (caller_id <> callee_id)
);

CREATE INDEX IF NOT EXISTS idx_calls_callee_status ON calls(callee_id, status, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_calls_caller_status ON calls(caller_id, status, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_calls_participants ON calls(caller_id, callee_id, created_at DESC);

-- Enable RLS
ALTER TABLE calls ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "calls: participants select" ON calls;
DROP POLICY IF EXISTS "calls: caller insert" ON calls;
DROP POLICY IF EXISTS "calls: callee update" ON calls;

-- Both participants can read the call (history + signaling)
CREATE POLICY "calls: participants select"
  ON calls FOR SELECT
  USING (caller_id = auth.uid() OR callee_id = auth.uid());

-- Caller creates a call (callee must exist and differ — enforced by CHECK)
CREATE POLICY "calls: caller insert"
  ON calls FOR INSERT
  WITH CHECK (caller_id = auth.uid());

-- Callee (or caller, for ending/cancelling) can transition status
CREATE POLICY "calls: callee update"
  ON calls FOR UPDATE
  USING (caller_id = auth.uid() OR callee_id = auth.uid());

-- Realtime: allow broadcasting changes on calls for signaling
ALTER PUBLICATION supabase_realtime ADD TABLE calls;
