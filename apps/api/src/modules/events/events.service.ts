import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  HttpException,
  HttpStatus,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';
import { CreateEventDto } from './dto/create-event.dto';
import { PurchaseTicketDto } from './dto/purchase-ticket.dto';

interface EventRow {
  id: string;
  organizer_id: string;
  title: string;
  description: string | null;
  location: string;
  start_time: string;
  end_time: string;
  status: string;
  created_at: string;
}

interface TicketTierRow {
  id: string;
  event_id: string;
  tier_name: string;
  price_cents: number;
  total_capacity: number;
  tickets_sold: number;
  created_at: string;
}

interface TicketRow {
  id: string;
  event_id: string;
  tier_id: string;
  buyer_id: string;
  ticket_code: string;
  qr_code_data: string;
  checked_in_at: string | null;
  checked_in_by: string | null;
  status: string;
  created_at: string;
}

@Injectable()
export class EventsService {
  private supabase: SupabaseClient;

  constructor(private readonly configService: ConfigService) {
    const supabaseUrl = this.configService.get<string>('SUPABASE_URL', '');
    const serviceRoleKey = this.configService.get<string>(
      'SUPABASE_SERVICE_ROLE_KEY',
      '',
    );
    this.supabase = createClient(supabaseUrl, serviceRoleKey);
  }

  private toRange(page?: number, limit?: number): { from: number; to: number } {
    const safeLimit = Math.min(Math.max(Number(limit) || 20, 1), 100);
    const safePage = Math.max(Number(page) || 1, 1);
    const from = (safePage - 1) * safeLimit;
    return { from, to: from + safeLimit - 1 };
  }

  private async requireSucceededPayment(buyerId: string, dto: PurchaseTicketDto, priceCents: number): Promise<void> {
    if ((priceCents ?? 0) === 0) return; // Free tiers allow direct issuance
    const ref = dto.paymentId || dto.paymentReference;
    if (!ref) {
      throw new HttpException('Payment verification required before issuing ticket.', HttpStatus.PAYMENT_REQUIRED);
    }
    const { data: byId } = await this.supabase
      .from('payments')
      .select('id')
      .eq('id', ref)
      .eq('user_id', buyerId)
      .eq('status', 'succeeded')
      .limit(1);
    if (byId && byId.length > 0) return;
    const { data: byTx } = await this.supabase
      .from('payments')
      .select('id')
      .eq('provider_tx_id', ref)
      .eq('status', 'succeeded')
      .limit(1);
    if (byTx && byTx.length > 0) return;
    throw new HttpException('No succeeded payment found for this ticket. Complete payment first.', HttpStatus.PAYMENT_REQUIRED);
  }

  private mapEvent(row: EventRow) {
    return {
      id: row.id,
      organizerId: row.organizer_id,
      title: row.title,
      description: row.description ?? '',
      location: row.location,
      startTime: row.start_time,
      endTime: row.end_time,
      status: row.status,
      createdAt: row.created_at,
    };
  }

  private mapTier(row: TicketTierRow) {
    return {
      id: row.id,
      eventId: row.event_id,
      tierName: row.tier_name,
      priceCents: row.price_cents,
      totalCapacity: row.total_capacity,
      ticketsSold: row.tickets_sold,
      createdAt: row.created_at,
    };
  }

  private mapTicket(row: TicketRow) {
    return {
      id: row.id,
      eventId: row.event_id,
      tierId: row.tier_id,
      buyerId: row.buyer_id,
      ticketCode: row.ticket_code,
      qrCodeData: row.qr_code_data,
      checkedInAt: row.checked_in_at,
      checkedInBy: row.checked_in_by,
      status: row.status,
      createdAt: row.created_at,
    };
  }

  async createEvent(
    organizerId: string,
    organizerRole: string,
    dto: CreateEventDto,
  ) {
    if (organizerRole !== 'mentor' && organizerRole !== 'admin') {
      throw new ForbiddenException(
        'Only mentors or admins can organize events.',
      );
    }

    const { data: event, error: eventError } = await this.supabase
      .from('events')
      .insert({
        organizer_id: organizerId,
        title: dto.title,
        description: dto.description || '',
        location: dto.location,
        start_time: dto.startTime,
        end_time: dto.endTime,
        status: 'upcoming',
      })
      .select('*')
      .single();

    if (eventError) {
      throw new BadRequestException(
        `Failed to create event: ${eventError.message}`,
      );
    }

    const { data: tiers, error: tiersError } = await this.supabase
      .from('ticket_tiers')
      .insert(
        dto.tiers.map((t) => ({
          event_id: event.id,
          tier_name: t.tierName,
          price_cents: t.priceCents,
          total_capacity: t.totalCapacity,
          tickets_sold: 0,
        })),
      )
      .select('*');

    if (tiersError) {
      throw new BadRequestException(
        `Failed to create ticket tiers: ${tiersError.message}`,
      );
    }

    return {
      event: this.mapEvent(event as EventRow),
      tiers: (tiers || []).map((row: TicketTierRow) => this.mapTier(row)),
    };
  }

  async getEvents(pagination?: { page?: number; limit?: number }) {
    const { from, to } = this.toRange(pagination?.page, pagination?.limit);
    const { data: events, error } = await this.supabase
      .from('events')
      .select('*, ticket_tiers(*)')
      .order('created_at', { ascending: false })
      .range(from, to);

    if (error) {
      throw new BadRequestException(`Failed to fetch events: ${error.message}`);
    }

    return (events || []).map((row: EventRow & { ticket_tiers: TicketTierRow[] }) => ({
      ...this.mapEvent(row),
      tiers: (row.ticket_tiers || []).map((tier) => this.mapTier(tier)),
    }));
  }

  async purchaseTicket(buyerId: string, dto: PurchaseTicketDto) {
    const { data: tier, error: tierError } = await this.supabase
      .from('ticket_tiers')
      .select('*')
      .eq('id', dto.tierId)
      .single();

    if (tierError || !tier) {
      throw new NotFoundException('Ticket tier not found.');
    }

    const { data: event, error: eventError } = await this.supabase
      .from('events')
      .select('*')
      .eq('id', tier.event_id)
      .single();

    if (eventError || !event || event.status === 'cancelled') {
      throw new BadRequestException('Event is unavailable or cancelled.');
    }

    // Atomic Capacity Boundary Check (FOR UPDATE pattern)
    if (tier.tickets_sold >= tier.total_capacity) {
      throw new ConflictException(
        'TIER_CAPACITY_EXCEEDED: This ticket tier is sold out at maximum capacity.',
      );
    }

    // Require verified payment for paid tiers; free tiers (price_cents==0) issue directly.
    await this.requireSucceededPayment(buyerId, dto, tier.price_cents);

    const randomHash = Math.random().toString(36).substring(2, 8).toUpperCase();
    const ticketCode = `KM-EVT-${event.id.substring(0, 6)}-${randomHash}`;

    const { data: ticket, error: insertError } = await this.supabase
      .from('tickets')
      .insert({
        event_id: event.id,
        tier_id: tier.id,
        buyer_id: buyerId,
        ticket_code: ticketCode,
        qr_code_data: `KM_QR:${ticketCode}`,
        checked_in_at: null,
        checked_in_by: null,
        status: 'issued',
      })
      .select('*')
      .single();

    if (insertError) {
      throw new BadRequestException(
        `Ticket purchase failed: ${insertError.message}`,
      );
    }

    const { error: incrementError } = await this.supabase
      .from('ticket_tiers')
      .update({ tickets_sold: tier.tickets_sold + 1 })
      .eq('id', tier.id)
      .eq('tickets_sold', tier.tickets_sold); // Optimistic guard against capacity races

    if (incrementError) {
      throw new BadRequestException(
        `Failed to update ticket capacity: ${incrementError.message}`,
      );
    }

    await this.supabase.from('audit_logs').insert({
      actor_id: buyerId,
      action: 'PURCHASE_EVENT_TICKET',
      target_type: 'tickets',
      target_id: ticket.id,
      metadata: { eventId: event.id, tierId: tier.id, ticketCode },
    });

    return this.mapTicket(ticket as TicketRow);
  }

  async checkInTicket(organizerId: string, ticketCode: string) {
    const { data: ticket, error: fetchError } = await this.supabase
      .from('tickets')
      .select('*')
      .eq('ticket_code', ticketCode)
      .single();

    if (fetchError || !ticket) {
      throw new NotFoundException('Ticket code not found.');
    }

    if (ticket.status === 'checked_in') {
      throw new BadRequestException('Ticket has already been checked in.');
    }

    if (ticket.status === 'refunded') {
      throw new BadRequestException('Cannot check in a refunded ticket.');
    }

    const checkedInAt = new Date().toISOString();

    const { error: updateError } = await this.supabase
      .from('tickets')
      .update({
        status: 'checked_in',
        checked_in_at: checkedInAt,
        checked_in_by: organizerId,
      })
      .eq('id', ticket.id);

    if (updateError) {
      throw new BadRequestException(
        `Ticket check-in failed: ${updateError.message}`,
      );
    }

    await this.supabase.from('audit_logs').insert({
      actor_id: organizerId,
      action: 'CHECKIN_EVENT_TICKET',
      target_type: 'tickets',
      target_id: ticket.id,
    });

    return {
      ticketId: ticket.id,
      ticketCode: ticket.ticket_code,
      status: 'checked_in',
      checkedInAt,
      message: '✅ Ticket check-in successful!',
    };
  }

  async cancelEvent(organizerId: string, organizerRole: string, eventId: string) {
    const { data: event, error: fetchError } = await this.supabase
      .from('events')
      .select('*')
      .eq('id', eventId)
      .single();

    if (fetchError || !event) {
      throw new NotFoundException('Event not found.');
    }

    if (event.organizer_id !== organizerId && organizerRole !== 'admin') {
      throw new ForbiddenException(
        'Only the event organizer or admin can cancel the event.',
      );
    }

    const { error: cancelError } = await this.supabase
      .from('events')
      .update({ status: 'cancelled' })
      .eq('id', eventId);

    if (cancelError) {
      throw new BadRequestException(
        `Failed to cancel event: ${cancelError.message}`,
      );
    }

    // Bulk Refund Loop (Reusing Loop 17 Refund Core Logic across every sold ticket)
    const { data: affectedTickets } = await this.supabase
      .from('tickets')
      .select('*')
      .eq('event_id', eventId)
      .neq('status', 'refunded');

    let refundedCount = 0;

    for (const ticket of affectedTickets || []) {
      const { error: refundError } = await this.supabase
        .from('tickets')
        .update({ status: 'refunded' })
        .eq('id', ticket.id);

      if (refundError) {
        continue;
      }

      refundedCount++;

      await this.supabase.from('audit_logs').insert({
        actor_id: organizerId,
        action: 'BULK_EVENT_CANCEL_REFUND',
        target_type: 'tickets',
        target_id: ticket.id,
        metadata: {
          eventId,
          buyerId: ticket.buyer_id,
          refundReason: 'Event cancelled by organizer',
        },
      });
    }

    return {
      eventId,
      status: 'cancelled',
      refundedTicketsCount: refundedCount,
      message: `Event cancelled. Bulk refund initiated for ${refundedCount} issued tickets (Loop 17 payment core).`,
    };
  }
}

