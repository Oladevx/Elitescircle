-- ============================================================
-- KingdomMentor Migration 00050: Security Hardening Pass Schema
-- Security incident logging table for RBAC violations, rate-limit breaches,
-- unauthorized access attempts, and strict security RLS policies.
-- ============================================================

-- 1. Create security_audit_events table
CREATE TABLE IF NOT EXISTS security_audit_events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  event_type TEXT NOT NULL CHECK (event_type IN ('UNAUTHORIZED_ACCESS', 'RATE_LIMIT_EXCEEDED', 'RBAC_VIOLATION', 'VALIDATION_FAILED', 'SUSPICIOUS_PAYLOAD')),
  user_id UUID REFERENCES users(id) ON DELETE SET NULL,
  ip_address TEXT DEFAULT '127.0.0.1',
  request_path TEXT NOT NULL,
  severity TEXT NOT NULL DEFAULT 'warning' CHECK (severity IN ('info', 'warning', 'critical')),
  details JSONB DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_security_events_type ON security_audit_events(event_type, severity);
CREATE INDEX IF NOT EXISTS idx_security_events_user ON security_audit_events(user_id);
CREATE INDEX IF NOT EXISTS idx_security_events_date ON security_audit_events(created_at DESC);

-- Enable RLS
ALTER TABLE security_audit_events ENABLE ROW LEVEL SECURITY;

-- Drop legacy policies if present
DROP POLICY IF EXISTS "security_audit_events: admin select only" ON security_audit_events;

-- RLS Policy: Admin Only Read
CREATE POLICY "security_audit_events: admin select only"
  ON security_audit_events FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM users
      WHERE id = auth.uid() AND role = 'admin'
    )
  );
