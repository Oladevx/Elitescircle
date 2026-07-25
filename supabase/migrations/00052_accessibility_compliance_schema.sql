-- ============================================================
-- KingdomMentor Migration 00052: Accessibility Compliance Schema
-- WCAG AA accessibility audit table tracking contrast ratios, screen reader
-- semantic labels, keyboard navigation focus order, and walkthrough tests.
-- ============================================================

-- 1. Create accessibility_audit_logs table
CREATE TABLE IF NOT EXISTS accessibility_audit_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  element_id TEXT NOT NULL,
  wcag_criterion TEXT NOT NULL CHECK (wcag_criterion IN ('1.4.3_CONTRAST', '1.3.1_INFO_AND_RELATIONSHIPS', '2.1.1_KEYBOARD', '2.4.3_FOCUS_ORDER', '4.1.2_NAME_ROLE_VALUE')),
  status TEXT NOT NULL DEFAULT 'PASSED' CHECK (status IN ('PASSED', 'FAILED', 'WARNING')),
  contrast_ratio NUMERIC(4, 2) DEFAULT 4.50,
  screen_reader_label TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Index
CREATE INDEX IF NOT EXISTS idx_access_logs_criterion ON accessibility_audit_logs(wcag_criterion, status);

-- Enable RLS
ALTER TABLE accessibility_audit_logs ENABLE ROW LEVEL SECURITY;

-- Drop legacy policies if present
DROP POLICY IF EXISTS "accessibility_audit_logs: admin select only" ON accessibility_audit_logs;

-- RLS Policy: Admin Only Read
CREATE POLICY "accessibility_audit_logs: admin select only"
  ON accessibility_audit_logs FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM users
      WHERE id = auth.uid() AND role = 'admin'
    )
  );
