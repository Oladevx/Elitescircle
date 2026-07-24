-- ============================================================
-- KingdomMentor Migration 00029: Assignments & Submissions Schema
-- Adds assignments, versioned student submissions, grading, and RLS policies.
-- ============================================================

-- Create assignments table
CREATE TABLE IF NOT EXISTS assignments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  lesson_id UUID NOT NULL REFERENCES lessons(id) ON DELETE CASCADE,
  prompt TEXT NOT NULL,
  submission_type TEXT NOT NULL DEFAULT 'text' CHECK (submission_type IN ('text', 'file', 'both')),
  max_score INT NOT NULL DEFAULT 100 CHECK (max_score > 0),
  due_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Create submissions table (Versioned)
CREATE TABLE IF NOT EXISTS submissions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  assignment_id UUID NOT NULL REFERENCES assignments(id) ON DELETE CASCADE,
  student_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  version INT NOT NULL DEFAULT 1 CHECK (version >= 1),
  text_content TEXT,
  file_asset_id UUID REFERENCES media_assets(id) ON DELETE SET NULL,
  score INT CHECK (score >= 0),
  feedback TEXT,
  status TEXT NOT NULL DEFAULT 'submitted' CHECK (status IN ('submitted', 'graded', 'resubmission_requested')),
  graded_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT uq_assignment_student_version UNIQUE (assignment_id, student_id, version)
);

-- Indexes for fast roster query
CREATE INDEX IF NOT EXISTS idx_assignments_lesson ON assignments(lesson_id);
CREATE INDEX IF NOT EXISTS idx_submissions_assignment_student ON submissions(assignment_id, student_id, version DESC);
CREATE INDEX IF NOT EXISTS idx_submissions_status ON submissions(status);

-- Enable RLS
ALTER TABLE assignments ENABLE ROW LEVEL SECURITY;
ALTER TABLE submissions ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if any
DROP POLICY IF EXISTS "assignments: mentor manage own" ON assignments;
DROP POLICY IF EXISTS "assignments: student read enrolled" ON assignments;
DROP POLICY IF EXISTS "submissions: student manage own" ON submissions;
DROP POLICY IF EXISTS "submissions: mentor read program submissions" ON submissions;

-- RLS Policy: Mentors manage assignments for their lessons
CREATE POLICY "assignments: mentor manage own"
  ON assignments FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM lessons l
      JOIN modules m ON m.id = l.module_id
      JOIN programs p ON p.id = m.program_id
      WHERE l.id = assignments.lesson_id AND p.mentor_id = auth.uid()
    )
  );

-- RLS Policy: Students read assignments for enrolled programs
CREATE POLICY "assignments: student read enrolled"
  ON assignments FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM lessons l
      JOIN modules m ON m.id = l.module_id
      JOIN enrollments e ON e.program_id = m.program_id
      WHERE l.id = assignments.lesson_id AND e.student_id = auth.uid() AND e.status = 'active'
    ) OR EXISTS (
      SELECT 1 FROM lessons l
      JOIN modules m ON m.id = l.module_id
      JOIN programs p ON p.id = m.program_id
      WHERE l.id = assignments.lesson_id AND p.mentor_id = auth.uid()
    )
  );

-- RLS Policy: Students manage their own submissions
CREATE POLICY "submissions: student manage own"
  ON submissions FOR ALL
  USING (student_id = auth.uid());

-- RLS Policy: Mentors read and grade program submissions
CREATE POLICY "submissions: mentor read program submissions"
  ON submissions FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM assignments a
      JOIN lessons l ON l.id = a.lesson_id
      JOIN modules m ON m.id = l.module_id
      JOIN programs p ON p.id = m.program_id
      WHERE a.id = submissions.assignment_id AND p.mentor_id = auth.uid()
    )
  );
