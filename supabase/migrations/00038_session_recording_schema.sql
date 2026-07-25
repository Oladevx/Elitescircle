-- ============================================================
-- KingdomMentor Migration 00038: Session Recording Schema
-- Opt-in Jitsi session recording, Cloudflare R2 storage keys,
-- short-lived signed URL playback, and mid-session failure tracking.
-- ============================================================

-- 1. Add recording columns to live_sessions table
ALTER TABLE live_sessions 
  ADD COLUMN IF NOT EXISTS is_recording_enabled BOOLEAN NOT NULL DEFAULT false,
  ADD COLUMN IF NOT EXISTS recording_status TEXT NOT NULL DEFAULT 'none' 
    CHECK (recording_status IN ('none', 'recording', 'processing', 'ready', 'failed')),
  ADD COLUMN IF NOT EXISTS recording_r2_key TEXT,
  ADD COLUMN IF NOT EXISTS recording_duration_seconds INT,
  ADD COLUMN IF NOT EXISTS recording_failure_reason TEXT;

-- Index
CREATE INDEX IF NOT EXISTS idx_live_sessions_recording ON live_sessions(recording_status);
