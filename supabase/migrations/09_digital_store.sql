-- ====================================================================
-- KINGDOMMENTOR - PHASE 9: DIGITAL STORE MIGRATION SQL
-- ====================================================================

-- 1. CUSTOM ENUMS
CREATE TYPE public.product_type AS ENUM ('ebook_pdf', 'audio_mp3', 'workbook_pdf', 'gated_link', 'resource_bundle');
CREATE TYPE public.product_purchase_status AS ENUM ('pending', 'completed', 'refunded');

-- 2. TABLES

-- Digital Products Table
CREATE TABLE IF NOT EXISTS public.digital_products (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  mentor_id UUID NOT NULL REFERENCES public.mentor_profiles(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  product_type public.product_type NOT NULL DEFAULT 'ebook_pdf',
  price NUMERIC(10,2) NOT NULL DEFAULT 0.00,
  cover_image_url TEXT NULL,
  r2_file_key TEXT NOT NULL,
  file_size_bytes BIGINT NOT NULL DEFAULT 0,
  is_published BOOLEAN NOT NULL DEFAULT TRUE,
  sales_count INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Product Purchases Table
CREATE TABLE IF NOT EXISTS public.product_purchases (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  product_id UUID NOT NULL REFERENCES public.digital_products(id) ON DELETE CASCADE,
  buyer_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  payment_tx_id UUID REFERENCES public.payment_transactions(id) ON DELETE SET NULL,
  amount_paid NUMERIC(10,2) NOT NULL,
  status public.product_purchase_status NOT NULL DEFAULT 'completed',
  download_count INTEGER NOT NULL DEFAULT 0,
  max_downloads_allowed INTEGER NOT NULL DEFAULT 3,
  purchased_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  refunded_at TIMESTAMPTZ NULL,
  CONSTRAINT unique_buyer_product_purchase UNIQUE (product_id, buyer_id)
);

-- Product Download Logs Table
CREATE TABLE IF NOT EXISTS public.product_download_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  purchase_id UUID NOT NULL REFERENCES public.product_purchases(id) ON DELETE CASCADE,
  ip_address TEXT NULL,
  user_agent TEXT NULL,
  downloaded_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. RLS POLICIES

ALTER TABLE public.digital_products ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.product_purchases ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.product_download_logs ENABLE ROW LEVEL SECURITY;

-- Digital Products Policies
CREATE POLICY "Public can view published digital products"
  ON public.digital_products FOR SELECT
  USING (is_published = true OR auth.uid() = mentor_id OR public.is_admin(auth.uid()));

CREATE POLICY "Mentors can manage their digital products"
  ON public.digital_products FOR ALL
  USING (auth.uid() = mentor_id OR public.is_admin(auth.uid()));

-- Product Purchases Policies
CREATE POLICY "Buyers and mentors can view purchases"
  ON public.product_purchases FOR SELECT
  USING (
    auth.uid() = buyer_id OR
    EXISTS (SELECT 1 FROM public.digital_products WHERE id = product_id AND mentor_id = auth.uid()) OR
    public.is_admin(auth.uid())
  );

CREATE POLICY "No direct insert on purchases"
  ON public.product_purchases FOR INSERT
  WITH CHECK (false);

-- 4. SECURITY DEFINER RPC: Purchase Digital Product
CREATE OR REPLACE FUNCTION public.purchase_digital_product(
  p_product_id UUID,
  p_payment_tx_id UUID DEFAULT NULL
)
RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_buyer_id UUID := auth.uid();
  v_product public.digital_products%ROWTYPE;
  v_purchase_id UUID;
BEGIN
  IF v_buyer_id IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  SELECT * INTO v_product FROM public.digital_products WHERE id = p_product_id AND is_published = true;

  IF v_product.id IS NULL THEN
    RAISE EXCEPTION 'Product not found or unavailable';
  END IF;

  -- Insert or set status completed
  INSERT INTO public.product_purchases (
    product_id, buyer_id, payment_tx_id, amount_paid, status
  )
  VALUES (
    p_product_id, v_buyer_id, p_payment_tx_id, v_product.price, 'completed'
  )
  ON CONFLICT (product_id, buyer_id) DO UPDATE SET status = 'completed'
  RETURNING id INTO v_purchase_id;

  -- Increment product sales count
  UPDATE public.digital_products
  SET sales_count = sales_count + 1
  WHERE id = p_product_id;

  RETURN v_purchase_id;
END;
$$;

-- 5. INDEXES
CREATE INDEX IF NOT EXISTS idx_products_mentor ON public.digital_products (mentor_id);
CREATE INDEX IF NOT EXISTS idx_purchases_buyer ON public.product_purchases (buyer_id);
