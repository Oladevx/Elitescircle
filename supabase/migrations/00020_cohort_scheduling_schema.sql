-- ============================================================
-- KingdomMentor Migration 00020: Cohort Scheduling & Domain Events
-- Adds cohort_schedules table and domain_events queue table.
-- ============================================================

-- Create cohort_schedules table
CREATE TABLE IF NOT EXISTS cohort_schedules (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  program_id UUID NOT NULL REFERENCES programs(id) ON DELETE CASCADE,
  cohort_name TEXT NOT NULL,
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  meeting_day_of_week INT NOT NULL CHECK (meeting_day_of_week BETWEEN 1 AND 7), -- 1=Monday, 7=Sunday
  meeting_start_time TIME NOT NULL,
  meeting_end_time TIME NOT NULL,
  timezone TEXT NOT NULL DEFAULT 'UTC',
  max_capacity INT NOT NULL DEFAULT 25 CHECK (max_capacity > 0),
  enrolled_count INT NOT NULL DEFAULT 0 CHECK (enrolled_count >= 0),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Index on program_id for fast lookup
CREATE INDEX IF NOT EXISTS idx_cohort_schedules_program ON cohort_schedules(program_id);

-- Create domain_events table for event-driven system notifications (consumed by Loop 34)
CREATE TABLE IF NOT EXISTS domain_events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  event_type TEXT NOT NULL,
  aggregate_type TEXT NOT NULL,
  aggregate_id UUID NOT NULL,
  payload JSONB NOT NULL DEFAULT '{}'::jsonb,
  processed BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_domain_events_unprocessed ON domain_events(processed, created_at);

-- Enable RLS
ALTER TABLE cohort_schedules ENABLE ROW LEVEL SECURITY;
ALTER TABLE domain_events ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if any
DROP POLICY IF EXISTS "cohort_schedules: mentor full access own program" ON cohort_schedules;
DROP POLICY IF EXISTS "cohort_schedules: public read" ON cohort_schedules;

-- RLS Policy: Mentors can manage cohort schedules for their own programs
CREATE POLICY "cohort_schedules: mentor full access own program"
  ON cohort_schedules FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM programs p
      WHERE p.id = cohort_schedules.program_id AND p.mentor_id = auth.uid()
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM programs p
      WHERE p.id = cohort_schedules.program_id AND p.mentor_id = auth.uid()
    )
  );

-- RLS Policy: Public and students can view cohort schedules
CREATE POLICY "cohort_schedules: public read"
  ON cohort_schedules FOR SELECT
  USING (TRUE);
