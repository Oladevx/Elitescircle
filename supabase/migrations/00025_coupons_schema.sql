-- ============================================================
-- KingdomMentor Migration 00025: Coupons & Discounts Schema
-- Adds coupons table with atomic row-locking redemption function.
-- ============================================================

-- Create coupons table
CREATE TABLE IF NOT EXISTS coupons (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  mentor_id UUID NOT NULL REFERENCES mentor_profiles(user_id) ON DELETE CASCADE,
  program_id UUID REFERENCES programs(id) ON DELETE CASCADE,
  code TEXT NOT NULL,
  discount_type TEXT NOT NULL CHECK (discount_type IN ('percentage', 'fixed_cents')),
  discount_value INT NOT NULL CHECK (discount_value > 0),
  expires_at TIMESTAMPTZ,
  max_redemptions INT CHECK (max_redemptions IS NULL OR max_redemptions > 0),
  redemption_count INT NOT NULL DEFAULT 0 CHECK (redemption_count >= 0),
  is_active BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT unique_mentor_coupon_code UNIQUE (mentor_id, code)
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_coupons_mentor_code ON coupons(mentor_id, UPPER(code));
CREATE INDEX IF NOT EXISTS idx_coupons_program ON coupons(program_id);

-- Enable RLS
ALTER TABLE coupons ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if any
DROP POLICY IF EXISTS "coupons: mentor manage own" ON coupons;
DROP POLICY IF EXISTS "coupons: public select active" ON coupons;

-- RLS Policy: Mentors can manage their own coupons
CREATE POLICY "coupons: mentor manage own"
  ON coupons FOR ALL
  USING (auth.uid() = mentor_id);

-- RLS Policy: Public/Students can view active coupons for checkout verification
CREATE POLICY "coupons: public select active"
  ON coupons FOR SELECT
  USING (is_active = true);

-- Stored Procedure: Atomic Coupon Redemption with SELECT FOR UPDATE row lock
CREATE OR REPLACE FUNCTION apply_coupon_atomic(
  p_code TEXT,
  p_mentor_id UUID,
  p_program_id UUID,
  p_original_price_cents INT
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_coupon RECORD;
  v_discount_cents INT := 0;
  v_final_price_cents INT := p_original_price_cents;
BEGIN
  -- Lock the target coupon row for update to prevent race conditions
  SELECT *
  INTO v_coupon
  FROM coupons
  WHERE UPPER(code) = UPPER(p_code) AND mentor_id = p_mentor_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'COUPON_NOT_FOUND' USING HINT = 'Invalid promo code for this mentor';
  END IF;

  IF NOT v_coupon.is_active THEN
    RAISE EXCEPTION 'COUPON_INACTIVE' USING HINT = 'This coupon is no longer active';
  END IF;

  IF v_coupon.expires_at IS NOT NULL AND v_coupon.expires_at < NOW() THEN
    RAISE EXCEPTION 'COUPON_EXPIRED' USING HINT = 'This coupon has expired';
  END IF;

  IF v_coupon.program_id IS NOT NULL AND v_coupon.program_id <> p_program_id THEN
    RAISE EXCEPTION 'COUPON_PROGRAM_MISMATCH' USING HINT = 'Coupon is not valid for this program';
  END IF;

  IF v_coupon.max_redemptions IS NOT NULL AND v_coupon.redemption_count >= v_coupon.max_redemptions THEN
    RAISE EXCEPTION 'COUPON_MAX_REDEMPTIONS_REACHED' USING HINT = 'Coupon maximum redemption limit reached';
  END IF;

  -- Calculate discount math
  IF v_coupon.discount_type = 'percentage' THEN
    v_discount_cents := ROUND(p_original_price_cents * (v_coupon.discount_value / 100.0));
  ELSIF v_coupon.discount_type = 'fixed_cents' THEN
    v_discount_cents := v_coupon.discount_value;
  END IF;

  IF v_discount_cents > p_original_price_cents THEN
    v_discount_cents := p_original_price_cents;
  END IF;

  v_final_price_cents := p_original_price_cents - v_discount_cents;

  -- Increment redemption_count atomically
  UPDATE coupons
  SET redemption_count = redemption_count + 1,
      updated_at = NOW()
  WHERE id = v_coupon.id;

  RETURN jsonb_build_object(
    'couponId', v_coupon.id,
    'code', UPPER(v_coupon.code),
    'discountType', v_coupon.discount_type,
    'discountValue', v_coupon.discount_value,
    'originalPriceCents', p_original_price_cents,
    'discountCents', v_discount_cents,
    'finalPriceCents', v_final_price_cents,
    'redemptionCount', v_coupon.redemption_count + 1
  );
END;
$$;
