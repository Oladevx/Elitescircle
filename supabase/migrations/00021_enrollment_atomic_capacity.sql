-- ============================================================
-- KingdomMentor Migration 00021: Enrollment Atomic Capacity Engine
-- Adds composite unique index and stored procedure with row-locking (FOR UPDATE).
-- ============================================================

-- Ensure unique composite index on enrollments (program_id, student_id)
CREATE UNIQUE INDEX IF NOT EXISTS idx_enrollments_program_student 
  ON enrollments(program_id, student_id);

-- Atomic enrollment PostgreSQL function with row-locking
CREATE OR REPLACE FUNCTION enroll_student_atomic(
  p_program_id UUID,
  p_student_id UUID,
  p_is_free BOOLEAN,
  p_cohort_id UUID DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_max_students INT;
  v_enrolled_count INT;
  v_status TEXT;
  v_enrollment_status TEXT;
  v_enrollment_id UUID;
  v_price_cents INT;
BEGIN
  -- Lock the program row for update to prevent concurrent race conditions
  SELECT max_students, enrolled_count, status, price_cents
  INTO v_max_students, v_enrolled_count, v_status, v_price_cents
  FROM programs
  WHERE id = p_program_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'PROGRAM_NOT_FOUND' USING HINT = 'Program ID does not exist';
  END IF;

  -- Check if program is archived or closed
  IF v_status IN ('closed', 'archived') THEN
    RAISE EXCEPTION 'PROGRAM_CLOSED' USING HINT = 'Program is closed to new enrollments';
  END IF;

  -- Check capacity boundary
  IF v_max_students IS NOT NULL AND v_enrolled_count >= v_max_students THEN
    RAISE EXCEPTION 'COHORT_FULL' USING HINT = 'Cohort max capacity reached';
  END IF;

  -- Check for existing enrollment
  IF EXISTS (SELECT 1 FROM enrollments WHERE program_id = p_program_id AND student_id = p_student_id) THEN
    RAISE EXCEPTION 'ALREADY_ENROLLED' USING HINT = 'Student is already enrolled in this program';
  END IF;

  -- Determine enrollment status
  IF p_is_free OR v_price_cents = 0 THEN
    v_enrollment_status := 'active';
  ELSE
    v_enrollment_status := 'pending_payment';
  END IF;

  -- Insert enrollment record
  INSERT INTO enrollments (
    program_id,
    student_id,
    cohort_id,
    status,
    enrolled_at
  ) VALUES (
    p_program_id,
    p_student_id,
    p_cohort_id,
    v_enrollment_status,
    NOW()
  )
  RETURNING id INTO v_enrollment_id;

  -- Increment program enrolled_count if status is active
  IF v_enrollment_status = 'active' THEN
    UPDATE programs
    SET enrolled_count = enrolled_count + 1,
        status = CASE 
          WHEN v_max_students IS NOT NULL AND (enrolled_count + 1) >= v_max_students THEN 'full'
          ELSE status 
        END,
        updated_at = NOW()
    WHERE id = p_program_id;

    -- Also update cohort_schedules enrolled_count if cohort specified
    IF p_cohort_id IS NOT NULL THEN
      UPDATE cohort_schedules
      SET enrolled_count = enrolled_count + 1,
          updated_at = NOW()
      WHERE id = p_cohort_id;
    END IF;
  END IF;

  RETURN jsonb_build_object(
    'enrollmentId', v_enrollment_id,
    'status', v_enrollment_status,
    'programId', p_program_id,
    'studentId', p_student_id,
    'requiresPayment', (v_enrollment_status = 'pending_payment')
  );
END;
$$;

-- RLS Policies on enrollments table
DROP POLICY IF EXISTS "enrollments: student read own" ON enrollments;
DROP POLICY IF EXISTS "enrollments: mentor read own program" ON enrollments;

CREATE POLICY "enrollments: student read own"
  ON enrollments FOR SELECT
  USING (auth.uid() = student_id);

CREATE POLICY "enrollments: mentor read own program"
  ON enrollments FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM programs p
      WHERE p.id = enrollments.program_id AND p.mentor_id = auth.uid()
    )
  );

CREATE POLICY "enrollments: student insert own"
  ON enrollments FOR INSERT
  WITH CHECK (auth.uid() = student_id);
