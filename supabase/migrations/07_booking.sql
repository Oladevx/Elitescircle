-- ====================================================================
-- KINGDOMMENTOR - PHASE 7: BOOKING & CONSULTATIONS MIGRATION SQL
-- ====================================================================

-- 1. CUSTOM ENUMS
CREATE TYPE public.booking_status AS ENUM ('held', 'confirmed', 'cancelled', 'rescheduled', 'completed');

-- 2. TABLES

-- Mentor Availability Schedules Table
CREATE TABLE IF NOT EXISTS public.mentor_availability_schedules (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  mentor_id UUID NOT NULL REFERENCES public.mentor_profiles(id) ON DELETE CASCADE,
  day_of_week INTEGER NOT NULL CHECK (day_of_week BETWEEN 1 AND 7), -- 1 = Monday, 7 = Sunday
  start_time_utc TIME NOT NULL,
  end_time_utc TIME NOT NULL,
  slot_duration_minutes INTEGER NOT NULL DEFAULT 60,
  buffer_minutes INTEGER NOT NULL DEFAULT 15,
  consultation_fee NUMERIC(10,2) NOT NULL DEFAULT 0.00,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Consultation Bookings Table
CREATE TABLE IF NOT EXISTS public.consultation_bookings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  mentor_id UUID NOT NULL REFERENCES public.mentor_profiles(id) ON DELETE CASCADE,
  student_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  start_time TIMESTAMPTZ NOT NULL,
  end_time TIMESTAMPTZ NOT NULL,
  status public.booking_status NOT NULL DEFAULT 'held',
  hold_expires_at TIMESTAMPTZ NULL,
  fee_amount NUMERIC(10,2) NOT NULL DEFAULT 0.00,
  payment_tx_id UUID REFERENCES public.payment_transactions(id) ON DELETE SET NULL,
  meeting_link TEXT NULL,
  student_notes TEXT NULL,
  cancellation_reason TEXT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. RLS POLICIES

ALTER TABLE public.mentor_availability_schedules ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.consultation_bookings ENABLE ROW LEVEL SECURITY;

-- Schedules Policies
CREATE POLICY "Public can view active mentor availability schedules"
  ON public.mentor_availability_schedules FOR SELECT
  USING (true);

CREATE POLICY "Mentors can manage their availability schedules"
  ON public.mentor_availability_schedules FOR ALL
  USING (auth.uid() = mentor_id OR public.is_admin(auth.uid()));

-- Bookings Policies
CREATE POLICY "Students and Mentors can view their consultation bookings"
  ON public.consultation_bookings FOR SELECT
  USING (
    auth.uid() = student_id OR
    auth.uid() = mentor_id OR
    public.is_admin(auth.uid())
  );

CREATE POLICY "No direct insert on bookings"
  ON public.consultation_bookings FOR INSERT
  WITH CHECK (false);

CREATE POLICY "Students and Mentors can update their bookings"
  ON public.consultation_bookings FOR UPDATE
  USING (
    auth.uid() = student_id OR
    auth.uid() = mentor_id OR
    public.is_admin(auth.uid())
  );

-- 4. SECURITY DEFINER RPCs

-- RPC 1: Hold Consultation Slot (Prevents Double Booking)
CREATE OR REPLACE FUNCTION public.hold_consultation_slot(
  p_mentor_id UUID,
  p_start_time TIMESTAMPTZ,
  p_end_time TIMESTAMPTZ,
  p_student_notes TEXT DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_student_id UUID := auth.uid();
  v_fee NUMERIC(10,2) := 0.00;
  v_booking_id UUID;
  v_hold_expires TIMESTAMPTZ;
BEGIN
  IF v_student_id IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  -- Lock existing bookings for this mentor to prevent race condition
  PERFORM 1 FROM public.consultation_bookings 
  WHERE mentor_id = p_mentor_id FOR UPDATE;

  -- Check overlap with confirmed or unexpired held bookings
  IF EXISTS (
    SELECT 1 FROM public.consultation_bookings
    WHERE mentor_id = p_mentor_id
      AND (
        status = 'confirmed' OR 
        (status = 'held' AND hold_expires_at > NOW())
      )
      AND (
        (start_time <= p_start_time AND end_time > p_start_time) OR
        (start_time < p_end_time AND end_time >= p_end_time) OR
        (p_start_time <= start_time AND p_end_time >= end_time)
      )
  ) THEN
    RETURN jsonb_build_object('success', false, 'error', 'This consultation slot is already reserved or held.');
  END IF;

  -- Fetch mentor consultation fee
  SELECT COALESCE(consultation_fee, 0.00) INTO v_fee 
  FROM public.mentor_availability_schedules 
  WHERE mentor_id = p_mentor_id AND is_active = true 
  LIMIT 1;

  v_hold_expires := NOW() + INTERVAL '10 minutes';

  -- Insert Held Booking
  INSERT INTO public.consultation_bookings (
    mentor_id, student_id, start_time, end_time, status, hold_expires_at, fee_amount, student_notes
  )
  VALUES (
    p_mentor_id, v_student_id, p_start_time, p_end_time, 'held', v_hold_expires, v_fee, p_student_notes
  )
  RETURNING id INTO v_booking_id;

  RETURN jsonb_build_object(
    'success', true, 
    'booking_id', v_booking_id, 
    'fee_amount', v_fee, 
    'hold_expires_at', v_hold_expires
  );
END;
$$;

-- RPC 2: Confirm Payment & Finalize Booking
CREATE OR REPLACE FUNCTION public.confirm_consultation_payment(
  p_booking_id UUID,
  p_payment_tx_id UUID DEFAULT NULL
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  UPDATE public.consultation_bookings
  SET 
    status = 'confirmed',
    hold_expires_at = NULL,
    payment_tx_id = p_payment_tx_id,
    meeting_link = 'https://meet.jit.si/KingdomMentor-' || SUBSTRING(p_booking_id::text FROM 1 FOR 8),
    updated_at = NOW()
  WHERE id = p_booking_id;
END;
$$;

-- 5. INDEXES
CREATE INDEX IF NOT EXISTS idx_bookings_mentor ON public.consultation_bookings (mentor_id);
CREATE INDEX IF NOT EXISTS idx_bookings_student ON public.consultation_bookings (student_id);
CREATE INDEX IF NOT EXISTS idx_bookings_start ON public.consultation_bookings (start_time);
