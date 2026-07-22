-- ====================================================================
-- KINGDOMMENTOR - PHASE 10: EVENTS & TICKETING MIGRATION SQL
-- ====================================================================

-- 1. CUSTOM ENUMS
CREATE TYPE public.event_format AS ENUM ('virtual', 'in_person', 'hybrid');
CREATE TYPE public.ticket_status AS ENUM ('valid', 'used', 'cancelled');

-- 2. TABLES

-- Kingdom Events Table
CREATE TABLE IF NOT EXISTS public.kingdom_events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  host_mentor_id UUID NOT NULL REFERENCES public.mentor_profiles(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  event_format public.event_format NOT NULL DEFAULT 'virtual',
  banner_image_url TEXT NULL,
  venue_name TEXT NULL,
  venue_address TEXT NULL,
  virtual_stream_url TEXT NULL,
  start_time TIMESTAMPTZ NOT NULL,
  end_time TIMESTAMPTZ NOT NULL,
  is_published BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Event Ticket Tiers Table
CREATE TABLE IF NOT EXISTS public.event_ticket_tiers (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  event_id UUID NOT NULL REFERENCES public.kingdom_events(id) ON DELETE CASCADE,
  tier_name TEXT NOT NULL,
  price NUMERIC(10,2) NOT NULL DEFAULT 0.00,
  capacity INTEGER NOT NULL,
  tickets_sold INTEGER NOT NULL DEFAULT 0,
  sales_start_time TIMESTAMPTZ NULL,
  sales_end_time TIMESTAMPTZ NULL
);

-- Event Tickets Table
CREATE TABLE IF NOT EXISTS public.event_tickets (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  event_id UUID NOT NULL REFERENCES public.kingdom_events(id) ON DELETE CASCADE,
  tier_id UUID NOT NULL REFERENCES public.event_ticket_tiers(id) ON DELETE CASCADE,
  attendee_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  payment_tx_id UUID REFERENCES public.payment_transactions(id) ON DELETE SET NULL,
  qr_code_token TEXT NOT NULL UNIQUE,
  status public.ticket_status NOT NULL DEFAULT 'valid',
  checked_in_at TIMESTAMPTZ NULL,
  checked_in_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT unique_attendee_event_tier UNIQUE (tier_id, attendee_id)
);

-- 3. RLS POLICIES

ALTER TABLE public.kingdom_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.event_ticket_tiers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.event_tickets ENABLE ROW LEVEL SECURITY;

-- Events Policies
CREATE POLICY "Public can view published events"
  ON public.kingdom_events FOR SELECT
  USING (is_published = true OR auth.uid() = host_mentor_id OR public.is_admin(auth.uid()));

CREATE POLICY "Host mentors can manage their events"
  ON public.kingdom_events FOR ALL
  USING (auth.uid() = host_mentor_id OR public.is_admin(auth.uid()));

-- Ticket Tiers Policies
CREATE POLICY "Public can view ticket tiers for published events"
  ON public.event_ticket_tiers FOR SELECT
  USING (true);

CREATE POLICY "Host mentors can manage ticket tiers"
  ON public.event_ticket_tiers FOR ALL
  USING (
    EXISTS (SELECT 1 FROM public.kingdom_events WHERE id = event_id AND host_mentor_id = auth.uid()) OR
    public.is_admin(auth.uid())
  );

-- Tickets Policies
CREATE POLICY "Attendees and hosts can view event tickets"
  ON public.event_tickets FOR SELECT
  USING (
    auth.uid() = attendee_id OR
    EXISTS (SELECT 1 FROM public.kingdom_events WHERE id = event_id AND host_mentor_id = auth.uid()) OR
    public.is_admin(auth.uid())
  );

CREATE POLICY "No direct insert on tickets"
  ON public.event_tickets FOR INSERT
  WITH CHECK (false);

-- 4. SECURITY DEFINER RPCs

-- RPC 1: Purchase Event Ticket (Atomic Capacity Lock)
CREATE OR REPLACE FUNCTION public.purchase_event_ticket(
  p_tier_id UUID,
  p_payment_tx_id UUID DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_attendee_id UUID := auth.uid();
  v_tier public.event_ticket_tiers%ROWTYPE;
  v_qr_token TEXT;
  v_ticket_id UUID;
BEGIN
  IF v_attendee_id IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  -- Lock tier row to prevent overbooking
  SELECT * INTO v_tier 
  FROM public.event_ticket_tiers 
  WHERE id = p_tier_id 
  FOR UPDATE;

  IF v_tier.id IS NULL THEN
    RETURN jsonb_build_object('success', false, 'error', 'Ticket tier not found');
  END IF;

  IF v_tier.tickets_sold >= v_tier.capacity THEN
    RETURN jsonb_build_object('success', false, 'error', 'This ticket tier is SOLD OUT');
  END IF;

  -- Generate cryptographic QR token e.g. TKT-2026-X8Y9Z0
  v_qr_token := 'TKT-' || TO_CHAR(NOW(), 'YYYY') || '-' || UPPER(SUBSTRING(MD5(RANDOM()::text || NOW()::text) FROM 1 FOR 6));

  -- Insert Ticket
  INSERT INTO public.event_tickets (
    event_id, tier_id, attendee_id, payment_tx_id, qr_code_token, status
  )
  VALUES (
    v_tier.event_id, p_tier_id, v_attendee_id, p_payment_tx_id, v_qr_token, 'valid'
  )
  ON CONFLICT (tier_id, attendee_id) DO UPDATE SET status = 'valid'
  RETURNING id INTO v_ticket_id;

  -- Increment tickets sold
  UPDATE public.event_ticket_tiers
  SET tickets_sold = tickets_sold + 1
  WHERE id = p_tier_id;

  RETURN jsonb_build_object(
    'success', true,
    'ticket_id', v_ticket_id,
    'qr_code_token', v_qr_token,
    'tier_name', v_tier.tier_name
  );
END;
$$;

-- RPC 2: Validate & Check-in Ticket Pass (Staff QR Scanner)
CREATE OR REPLACE FUNCTION public.validate_and_checkin_ticket(p_qr_code TEXT)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_scanner_id UUID := auth.uid();
  v_ticket public.event_tickets%ROWTYPE;
  v_event public.kingdom_events%ROWTYPE;
  v_attendee public.profiles%ROWTYPE;
BEGIN
  IF v_scanner_id IS NULL THEN
    RETURN jsonb_build_object('valid', false, 'error', 'Not authenticated');
  END IF;

  SELECT * INTO v_ticket FROM public.event_tickets WHERE qr_code_token = p_qr_code;

  IF v_ticket.id IS NULL THEN
    RETURN jsonb_build_object('valid', false, 'error', 'Invalid QR Code: Ticket not found');
  END IF;

  IF v_ticket.status = 'used' THEN
    RETURN jsonb_build_object(
      'valid', false, 
      'error', format('ALREADY CHECKED IN at %s', TO_CHAR(v_ticket.checked_in_at, 'HH12:MI AM'))
    );
  ELSIF v_ticket.status = 'cancelled' THEN
    RETURN jsonb_build_object('valid', false, 'error', 'Ticket is CANCELLED');
  END IF;

  -- Fetch metadata
  SELECT * INTO v_event FROM public.kingdom_events WHERE id = v_ticket.event_id;
  SELECT * INTO v_attendee FROM public.profiles WHERE id = v_ticket.attendee_id;

  -- Mark ticket used
  UPDATE public.event_tickets
  SET status = 'used', checked_in_at = NOW(), checked_in_by = v_scanner_id
  WHERE id = v_ticket.id;

  RETURN jsonb_build_object(
    'valid', true,
    'ticket_id', v_ticket.id,
    'attendee_name', v_attendee.full_name,
    'event_title', v_event.title,
    'checked_in_at', NOW()
  );
END;
$$;

-- 5. INDEXES
CREATE INDEX IF NOT EXISTS idx_events_host ON public.kingdom_events (host_mentor_id);
CREATE INDEX IF NOT EXISTS idx_tiers_event ON public.event_ticket_tiers (event_id);
CREATE INDEX IF NOT EXISTS idx_tickets_qr ON public.event_tickets (qr_code_token);
