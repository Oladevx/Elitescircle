-- ============================================================
-- KingdomMentor Migration 00040: Events & Ticketing Schema
-- Conferences/retreats, multi-tiered tickets, transactional capacity enforcement (FOR UPDATE),
-- QR code generation, check-in tracking, and bulk refund cancellation.
-- ============================================================

-- 1. Create events table
CREATE TABLE IF NOT EXISTS events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organizer_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  description TEXT,
  location TEXT NOT NULL,
  start_time TIMESTAMPTZ NOT NULL,
  end_time TIMESTAMPTZ NOT NULL,
  status TEXT NOT NULL DEFAULT 'upcoming' CHECK (status IN ('upcoming', 'live', 'ended', 'cancelled')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Index
CREATE INDEX IF NOT EXISTS idx_events_organizer ON events(organizer_id, status);

-- 2. Create ticket_tiers table
CREATE TABLE IF NOT EXISTS ticket_tiers (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  event_id UUID NOT NULL REFERENCES events(id) ON DELETE CASCADE,
  tier_name TEXT NOT NULL,
  price_cents INT NOT NULL CHECK (price_cents >= 0),
  total_capacity INT NOT NULL CHECK (total_capacity > 0),
  tickets_sold INT NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT chk_capacity CHECK (tickets_sold <= total_capacity)
);

-- Index
CREATE INDEX IF NOT EXISTS idx_ticket_tiers_event ON ticket_tiers(event_id);

-- 3. Create tickets table
CREATE TABLE IF NOT EXISTS tickets (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  event_id UUID NOT NULL REFERENCES events(id) ON DELETE CASCADE,
  tier_id UUID NOT NULL REFERENCES ticket_tiers(id) ON DELETE CASCADE,
  buyer_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  ticket_code TEXT UNIQUE NOT NULL,
  qr_code_data TEXT NOT NULL,
  checked_in_at TIMESTAMPTZ,
  checked_in_by UUID REFERENCES users(id),
  status TEXT NOT NULL DEFAULT 'issued' CHECK (status IN ('issued', 'checked_in', 'refunded')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Index
CREATE INDEX IF NOT EXISTS idx_tickets_buyer ON tickets(buyer_id, status);
CREATE INDEX IF NOT EXISTS idx_tickets_code ON tickets(ticket_code);

-- Enable RLS
ALTER TABLE events ENABLE ROW LEVEL SECURITY;
ALTER TABLE ticket_tiers ENABLE ROW LEVEL SECURITY;
ALTER TABLE tickets ENABLE ROW LEVEL SECURITY;

-- Drop legacy policies if present
DROP POLICY IF EXISTS "events: public select" ON events;
DROP POLICY IF EXISTS "events: organizer manage" ON events;
DROP POLICY IF EXISTS "tickets: participant select" ON tickets;

-- RLS Policies
CREATE POLICY "events: public select"
  ON events FOR SELECT USING (true);

CREATE POLICY "events: organizer manage"
  ON events FOR ALL USING (auth.uid() = organizer_id);

CREATE POLICY "tickets: participant select"
  ON tickets FOR SELECT USING (auth.uid() = buyer_id OR auth.uid() IN (SELECT organizer_id FROM events WHERE id = tickets.event_id));

-- 4. Stored Procedure: Atomic Ticket Purchase with FOR UPDATE Capacity Enforcement
CREATE OR REPLACE FUNCTION purchase_ticket_atomic(
  p_tier_id UUID,
  p_buyer_id UUID
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_tier RECORD;
  v_ticket_code TEXT;
  v_ticket_id UUID;
BEGIN
  -- Lock ticket_tier row FOR UPDATE to prevent capacity overflow race condition
  SELECT * INTO v_tier
  FROM ticket_tiers
  WHERE id = p_tier_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'TIER_NOT_FOUND' USING HINT = 'Ticket tier does not exist';
  END IF;

  IF v_tier.tickets_sold >= v_tier.total_capacity THEN
    RAISE EXCEPTION 'TIER_CAPACITY_EXCEEDED' USING HINT = 'This ticket tier is completely sold out.';
  END IF;

  -- Generate cryptographic ticket code
  v_ticket_code := 'KM-EVT-' || SUBSTRING(v_tier.event_id::text FROM 1 FOR 6) || '-' || UPPER(SUBSTRING(gen_random_uuid()::text FROM 1 FOR 8));

  -- Create ticket record
  INSERT INTO tickets (
    event_id,
    tier_id,
    buyer_id,
    ticket_code,
    qr_code_data,
    status
  )
  VALUES (
    v_tier.event_id,
    p_tier_id,
    p_buyer_id,
    v_ticket_code,
    'KM_QR:' || v_ticket_code,
    'issued'
  )
  RETURNING id INTO v_ticket_id;

  -- Increment tickets_sold count atomically
  UPDATE ticket_tiers
  SET tickets_sold = tickets_sold + 1
  WHERE id = p_tier_id;

  -- Audit log
  INSERT INTO audit_logs (actor_id, action, target_type, target_id, metadata)
  VALUES (
    p_buyer_id,
    'PURCHASE_EVENT_TICKET',
    'tickets',
    v_ticket_id,
    jsonb_build_object(
      'eventId', v_tier.event_id,
      'tierId', p_tier_id,
      'priceCents', v_tier.price_cents,
      'ticketCode', v_ticket_code
    )
  );

  RETURN jsonb_build_object(
    'ticketId', v_ticket_id,
    'eventId', v_tier.event_id,
    'tierId', p_tier_id,
    'buyerId', p_buyer_id,
    'ticketCode', v_ticket_code,
    'qrCodeData', 'KM_QR:' || v_ticket_code,
    'status', 'issued'
  );
END;
$$;
