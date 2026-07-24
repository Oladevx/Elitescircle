-- ============================================================
-- KingdomMentor Migration 00026: Refunds & Access Revocation Schema
-- Adds process_refund_atomic stored procedure for single-transaction revocation and audit logging.
-- ============================================================

CREATE OR REPLACE FUNCTION process_refund_atomic(
  p_payment_id UUID,
  p_refund_amount_cents INT,
  p_admin_id UUID,
  p_reason TEXT
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_payment RECORD;
  v_is_full_refund BOOLEAN := FALSE;
  v_new_status TEXT := 'refunded';
BEGIN
  -- Lock target payment row
  SELECT * INTO v_payment
  FROM payments
  WHERE id = p_payment_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'PAYMENT_NOT_FOUND' USING HINT = 'Payment record does not exist';
  END IF;

  IF v_payment.status = 'refunded' THEN
    RAISE EXCEPTION 'PAYMENT_ALREADY_REFUNDED' USING HINT = 'Payment has already been fully refunded';
  END IF;

  IF p_refund_amount_cents >= v_payment.amount_cents THEN
    v_is_full_refund := TRUE;
    v_new_status := 'refunded';
  ELSE
    v_is_full_refund := FALSE;
    v_new_status := 'partially_refunded';
  END IF;

  -- Update payment status and metadata
  UPDATE payments
  SET status = v_new_status,
      metadata = jsonb_set(
        COALESCE(metadata, '{}'::jsonb),
        '{refundHistory}',
        COALESCE(metadata->'refundHistory', '[]'::jsonb) || jsonb_build_object(
          'refundedCents', p_refund_amount_cents,
          'reason', p_reason,
          'refundedBy', p_admin_id,
          'refundedAt', NOW()
        )
      ),
      updated_at = NOW()
  WHERE id = p_payment_id;

  -- On full refund, revoke student enrollment access
  IF v_is_full_refund AND v_payment.enrollment_id IS NOT NULL THEN
    UPDATE enrollments
    SET status = 'refunded'
    WHERE id = v_payment.enrollment_id;

    -- Decrement program enrolled_count
    IF v_payment.program_id IS NOT NULL THEN
      UPDATE programs
      SET enrolled_count = GREATEST(0, enrolled_count - 1),
          updated_at = NOW()
      WHERE id = v_payment.program_id;
    END IF;
  END IF;

  -- Insert audit log record
  INSERT INTO audit_logs (actor_id, action, target_type, target_id, metadata)
  VALUES (
    p_admin_id,
    'PROCESS_REFUND',
    'payments',
    p_payment_id,
    jsonb_build_object(
      'refundAmountCents', p_refund_amount_cents,
      'isFullRefund', v_is_full_refund,
      'reason', p_reason,
      'programId', v_payment.program_id,
      'enrollmentId', v_payment.enrollment_id
    )
  );

  RETURN jsonb_build_object(
    'paymentId', p_payment_id,
    'status', v_new_status,
    'isFullRefund', v_is_full_refund,
    'refundAmountCents', p_refund_amount_cents,
    'enrollmentRevoked', v_is_full_refund AND (v_payment.enrollment_id IS NOT NULL)
  );
END;
$$;
