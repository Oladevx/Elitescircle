-- ============================================================
-- KingdomMentor Migration 00023: Payment Atomic Reconciliation & Refunds
-- Adds stored procedures for single-transaction payment finalization and refund revocation.
-- ============================================================

-- Atomic procedure to finalize a paid enrollment on payment success
CREATE OR REPLACE FUNCTION finalize_paid_enrollment_atomic(
  p_payment_id UUID,
  p_provider_tx_id TEXT DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_user_id UUID;
  v_program_id UUID;
  v_enrollment_id UUID;
  v_payment_status TEXT;
BEGIN
  -- Lock payment row for update
  SELECT user_id, program_id, enrollment_id, status
  INTO v_user_id, v_program_id, v_enrollment_id, v_payment_status
  FROM payments
  WHERE id = p_payment_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'PAYMENT_NOT_FOUND' USING HINT = 'Payment ID does not exist';
  END IF;

  -- Idempotency check: If already succeeded, return immediately
  IF v_payment_status = 'succeeded' THEN
    RETURN jsonb_build_object(
      'paymentId', p_payment_id,
      'status', 'succeeded',
      'isAlreadyFinalized', TRUE
    );
  END IF;

  -- Update payment status to succeeded
  UPDATE payments
  SET status = 'succeeded',
      provider_tx_id = COALESCE(p_provider_tx_id, provider_tx_id),
      updated_at = NOW()
  WHERE id = p_payment_id;

  -- Finalize enrollment status to active
  IF v_enrollment_id IS NOT NULL THEN
    UPDATE enrollments
    SET status = 'active',
        enrolled_at = NOW()
    WHERE id = v_enrollment_id;
  ELSIF v_program_id IS NOT NULL THEN
    -- Create enrollment if not linked yet
    INSERT INTO enrollments (program_id, student_id, status, enrolled_at)
    VALUES (v_program_id, v_user_id, 'active', NOW())
    ON CONFLICT (program_id, student_id) 
    DO UPDATE SET status = 'active', enrolled_at = NOW()
    RETURNING id INTO v_enrollment_id;

    -- Link created enrollment back to payment
    UPDATE payments SET enrollment_id = v_enrollment_id WHERE id = p_payment_id;
  END IF;

  -- Increment program enrolled_count
  IF v_program_id IS NOT NULL THEN
    UPDATE programs
    SET enrolled_count = enrolled_count + 1,
        updated_at = NOW()
    WHERE id = v_program_id;
  END IF;

  RETURN jsonb_build_object(
    'paymentId', p_payment_id,
    'enrollmentId', v_enrollment_id,
    'status', 'succeeded',
    'isAlreadyFinalized', FALSE
  );
END;
$$;

-- Atomic procedure to revoke enrollment access on refund
CREATE OR REPLACE FUNCTION revoke_refunded_enrollment_atomic(
  p_payment_id UUID
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_enrollment_id UUID;
  v_program_id UUID;
BEGIN
  -- Lock payment row
  SELECT enrollment_id, program_id
  INTO v_enrollment_id, v_program_id
  FROM payments
  WHERE id = p_payment_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'PAYMENT_NOT_FOUND';
  END IF;

  -- Mark payment as refunded
  UPDATE payments
  SET status = 'refunded',
      updated_at = NOW()
  WHERE id = p_payment_id;

  -- Revoke enrollment access
  IF v_enrollment_id IS NOT NULL THEN
    UPDATE enrollments
    SET status = 'refunded'
    WHERE id = v_enrollment_id;
  END IF;

  RETURN jsonb_build_object(
    'paymentId', p_payment_id,
    'enrollmentId', v_enrollment_id,
    'status', 'refunded'
  );
END;
$$;
