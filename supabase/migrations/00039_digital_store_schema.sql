-- ============================================================
-- KingdomMentor Migration 00039: Digital Store Schema
-- Standalone digital products (books, sermons, templates),
-- Loop 13/15 payment core integration, and permanent R2 download entitlements.
-- ============================================================

-- 1. Create digital_products table
CREATE TABLE IF NOT EXISTS digital_products (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  mentor_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  description TEXT,
  product_type TEXT NOT NULL CHECK (product_type IN ('book', 'sermon', 'template', 'course_bundle')),
  price_cents INT NOT NULL CHECK (price_cents >= 0),
  currency TEXT NOT NULL DEFAULT 'USD',
  r2_file_key TEXT NOT NULL,
  thumbnail_url TEXT,
  is_published BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Index
CREATE INDEX IF NOT EXISTS idx_digital_products_mentor ON digital_products(mentor_id, is_published);
CREATE INDEX IF NOT EXISTS idx_digital_products_type ON digital_products(product_type);

-- 2. Create digital_orders table
CREATE TABLE IF NOT EXISTS digital_orders (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  product_id UUID NOT NULL REFERENCES digital_products(id) ON DELETE CASCADE,
  buyer_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  mentor_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  amount_cents INT NOT NULL,
  platform_fee_cents INT NOT NULL,
  mentor_payout_cents INT NOT NULL,
  payment_intent_id TEXT,
  status TEXT NOT NULL DEFAULT 'paid' CHECK (status IN ('pending', 'paid', 'refunded')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Index
CREATE INDEX IF NOT EXISTS idx_digital_orders_buyer ON digital_orders(buyer_id, status);
CREATE INDEX IF NOT EXISTS idx_digital_orders_mentor ON digital_orders(mentor_id, status);

-- Enable RLS
ALTER TABLE digital_products ENABLE ROW LEVEL SECURITY;
ALTER TABLE digital_orders ENABLE ROW LEVEL SECURITY;

-- Drop legacy policies if present
DROP POLICY IF EXISTS "digital_products: public catalog select" ON digital_products;
DROP POLICY IF EXISTS "digital_products: mentor manage own" ON digital_products;
DROP POLICY IF EXISTS "digital_orders: participant select" ON digital_orders;

-- RLS Policies
CREATE POLICY "digital_products: public catalog select"
  ON digital_products FOR SELECT
  USING (is_published = true OR auth.uid() = mentor_id);

CREATE POLICY "digital_products: mentor manage own"
  ON digital_products FOR ALL
  USING (auth.uid() = mentor_id);

CREATE POLICY "digital_orders: participant select"
  ON digital_orders FOR SELECT
  USING (auth.uid() = buyer_id OR auth.uid() = mentor_id);
