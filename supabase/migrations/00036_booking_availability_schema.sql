-- ============================================================
-- KingdomMentor Migration 00036: Booking & Availability Schema
-- Mentor recurring availability windows, hold-then-confirm atomic booking flow,
-- FOR UPDATE row locking concurrency, and 24-hour cancellation policy.
-- ============================================================

-- 1. Create availability_slots table
CREATE TABLE IF NOT EXISTS availability_slots (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  mentor_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  day_of_week INT NOT NULL CHECK (day_of_week BETWEEN 0 AND 6), -- 0=Sun, 1=Mon, ..., 6=Sat
  start_time TIME NOT NULL,
  end_time TIME NOT NULL,
  timezone TEXT NOT NULL DEFAULT 'UTC',
  slot_duration_minutes INT NOT NULL DEFAULT 60,
  is_active BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Index
CREATE INDEX IF NOT EXISTS idx_availability_slots_mentor ON availability_slots(mentor_id, day_of_week, is_active);

-- 2. Create bookings table
CREATE TABLE IF NOT EXISTS bookings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  slot_id UUID NOT NULL REFERENCES availability_slots(id) ON DELETE CASCADE,
  mentor_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  student_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  start_time TIMESTAMPTZ NOT NULL,
  end_time TIMESTAMPTZ NOT NULL,
  status TEXT NOT NULL DEFAULT 'confirmed' CHECK (status IN ('held', 'confirmed', 'cancelled', 'completed')),
  cancellation_window_hours INT NOT NULL DEFAULT 24,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  confirmed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  cancelled_at TIMESTAMPTZ,
  is_late_cancellation BOOLEAN DEFAULT false
);

-- Index
CREATE INDEX IF NOT EXISTS idx_bookings_slot_time ON bookings(slot_id, start_time, end_time, status);
CREATE INDEX IF NOT EXISTS idx_bookings_student ON bookings(student_id, status);
CREATE INDEX IF NOT EXISTS idx_bookings_mentor ON bookings(mentor_id, status);

-- Enable RLS
ALTER TABLE availability_slots ENABLE ROW LEVEL SECURITY;
ALTER TABLE bookings ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if any
DROP POLICY IF EXISTS "availability_slots: public select" ON availability_slots;
DROP POLICY IF EXISTS "availability_slots: mentor manage own" ON availability_slots;
DROP POLICY IF EXISTS "bookings: participant select" ON bookings;
DROP POLICY IF EXISTS "bookings: student insert" ON bookings;

-- RLS Policies
CREATE POLICY "availability_slots: public select"
  ON availability_slots FOR SELECT USING (is_active = true);

CREATE POLICY "availability_slots: mentor manage own"
  ON availability_slots FOR ALL USING (auth.uid() = mentor_id);

CREATE POLICY "bookings: participant select"
  ON bookings FOR SELECT USING (auth.uid() = student_id OR auth.uid() = mentor_id);

CREATE POLICY "bookings: student insert"
  ON bookings FOR INSERT WITH CHECK (auth.uid() = student_id);

-- 3. Stored Procedure: Atomic Hold-Then-Confirm Booking Flow (FOR UPDATE Concurrency)
CREATE OR REPLACE FUNCTION book_slot_atomic(
  p_slot_id UUID,
  p_student_id UUID,
  p_start_time TIMESTAMPTZ,
  p_end_time TIMESTAMPTZ
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_slot RECORD;
  v_existing_booking UUID;
  v_new_booking_id UUID;
BEGIN
  -- Lock availability_slot row FOR UPDATE to prevent race condition
  SELECT * INTO v_slot
  FROM availability_slots
  WHERE id = p_slot_id AND is_active = true
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'SLOT_NOT_FOUND' USING HINT = 'Availability slot does not exist or is inactive';
  END IF;

  -- Check for existing active booking overlapping the requested time window
  SELECT id INTO v_existing_booking
  FROM bookings
  WHERE slot_id = p_slot_id
    AND status IN ('held', 'confirmed')
    AND start_time < p_end_time
    AND end_time > p_start_time
  FOR UPDATE;

  IF v_existing_booking IS NOT NULL THEN
    RAISE EXCEPTION 'SLOT_DOUBLE_BOOKING_PREVENTED' USING HINT = 'This slot has already been booked by another student.';
  END IF;

  -- Create confirmed booking atomically
  INSERT INTO bookings (
    slot_id,
    mentor_id,
    student_id,
    start_time,
    end_time,
    status,
    cancellation_window_hours
  )
  VALUES (
    p_slot_id,
    v_slot.mentor_id,
    p_student_id,
    p_start_time,
    p_end_time,
    'confirmed',
    24
  )
  RETURNING id INTO v_new_booking_id;

  -- Audit Log insertion
  INSERT INTO audit_logs (actor_id, action, target_type, target_id, metadata)
  VALUES (
    p_student_id,
    'BOOK_CONSULTATION_SLOT',
    'bookings',
    v_new_booking_id,
    jsonb_build_object(
      'slotId', p_slot_id,
      'mentorId', v_slot.mentor_id,
      'startTime', p_start_time,
      'endTime', p_end_time
    )
  );

  RETURN jsonb_build_object(
    'bookingId', v_new_booking_id,
    'slotId', p_slot_id,
    'mentorId', v_slot.mentor_id,
    'studentId', p_student_id,
    'startTime', p_start_time,
    'endTime', p_end_time,
    'status', 'confirmed'
  );
END;
$$;
