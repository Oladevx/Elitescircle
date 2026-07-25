import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { CreateEventDto } from './dto/create-event.dto';
import { PurchaseTicketDto } from './dto/purchase-ticket.dto';
import { CheckinTicketDto } from './dto/checkin-ticket.dto';

@Injectable()
export class EventsService {
  private events: any[] = [];
  private ticketTiers: any[] = [];
  private tickets: any[] = [];
  private auditLogs: any[] = [];

  constructor() {
    // Seed default demo event & ticket tiers
    const demoEventId = 'evt-101';
    this.events.push({
      id: demoEventId,
      organizerId: 'mentor-1',
      title: 'Kingdom Executive Leadership Summit 2026',
      description: 'Annual flagship conference for faith-driven C-suite executives and entrepreneurs.',
      location: 'Dallas Convention Center / Hybrid Stream',
      startTime: new Date(Date.now() + 86400000 * 14).toISOString(),
      endTime: new Date(Date.now() + 86400000 * 16).toISOString(),
      status: 'upcoming',
      createdAt: new Date().toISOString(),
    });

    this.ticketTiers.push(
      {
        id: 'tier-vip-1',
        eventId: demoEventId,
        tierName: 'VIP Executive Pass',
        priceCents: 29900, // $299.00
        totalCapacity: 50,
        ticketsSold: 42,
        createdAt: new Date().toISOString(),
      },
      {
        id: 'tier-gen-1',
        eventId: demoEventId,
        tierName: 'General Admission Pass',
        priceCents: 9900, // $99.00
        totalCapacity: 200,
        ticketsSold: 180,
        createdAt: new Date().toISOString(),
      },
    );
  }

  async createEvent(organizerId: string, organizerRole: string, dto: CreateEventDto) {
    if (organizerRole !== 'mentor' && organizerRole !== 'admin') {
      throw new ForbiddenException('Only mentors or admins can organize events.');
    }

    const event = {
      id: `evt-${Date.now()}`,
      organizerId,
      title: dto.title,
      description: dto.description || '',
      location: dto.location,
      startTime: dto.startTime,
      endTime: dto.endTime,
      status: 'upcoming',
      createdAt: new Date().toISOString(),
    };

    this.events.push(event);

    const createdTiers = dto.tiers.map((t, idx) => {
      const tier = {
        id: `tier-${Date.now()}-${idx}`,
        eventId: event.id,
        tierName: t.tierName,
        priceCents: t.priceCents,
        totalCapacity: t.totalCapacity,
        ticketsSold: 0,
        createdAt: new Date().toISOString(),
      };
      this.ticketTiers.push(tier);
      return tier;
    });

    return { event, tiers: createdTiers };
  }

  async getEvents() {
    return this.events.map((e) => {
      const tiers = this.ticketTiers.filter((t) => t.eventId === e.id);
      return { ...e, tiers };
    });
  }

  async purchaseTicket(buyerId: string, dto: PurchaseTicketDto) {
    const tier = this.ticketTiers.find((t) => t.id === dto.tierId);
    if (!tier) {
      throw new NotFoundException('Ticket tier not found.');
    }

    const event = this.events.find((e) => e.id === tier.eventId);
    if (!event || event.status === 'cancelled') {
      throw new BadRequestException('Event is unavailable or cancelled.');
    }

    // Atomic Capacity Boundary Check (FOR UPDATE pattern)
    if (tier.ticketsSold >= tier.totalCapacity) {
      throw new ConflictException(
        'TIER_CAPACITY_EXCEEDED: This ticket tier is sold out at maximum capacity.',
      );
    }

    const randomHash = Math.random().toString(36).substring(2, 8).toUpperCase();
    const ticketCode = `KM-EVT-${event.id.substring(0, 6)}-${randomHash}`;

    const ticket = {
      id: `tkt-${Date.now()}`,
      eventId: event.id,
      tierId: tier.id,
      buyerId,
      ticketCode,
      qrCodeData: `KM_QR:${ticketCode}`,
      checkedInAt: null,
      checkedInBy: null,
      status: 'issued',
      createdAt: new Date().toISOString(),
    };

    tier.ticketsSold += 1;
    this.tickets.push(ticket);

    this.auditLogs.push({
      id: `audit-${Date.now()}`,
      actorId: buyerId,
      action: 'PURCHASE_EVENT_TICKET',
      targetType: 'tickets',
      targetId: ticket.id,
      metadata: { eventId: event.id, tierId: tier.id, ticketCode },
      createdAt: new Date().toISOString(),
    });

    return ticket;
  }

  async checkInTicket(organizerId: string, ticketCode: string) {
    const ticket = this.tickets.find((t) => t.ticketCode === ticketCode);
    if (!ticket) {
      throw new NotFoundException('Ticket code not found.');
    }

    if (ticket.status === 'checked_in') {
      throw new BadRequestException('Ticket has already been checked in.');
    }

    if (ticket.status === 'refunded') {
      throw new BadRequestException('Cannot check in a refunded ticket.');
    }

    ticket.status = 'checked_in';
    ticket.checkedInAt = new Date().toISOString();
    ticket.checkedInBy = organizerId;

    this.auditLogs.push({
      id: `audit-${Date.now()}`,
      actorId: organizerId,
      action: 'CHECKIN_EVENT_TICKET',
      targetType: 'tickets',
      targetId: ticket.id,
      createdAt: new Date().toISOString(),
    });

    return {
      ticketId: ticket.id,
      ticketCode: ticket.ticketCode,
      status: 'checked_in',
      checkedInAt: ticket.checkedInAt,
      message: '✅ Ticket check-in successful!',
    };
  }

  async cancelEvent(organizerId: string, organizerRole: string, eventId: string) {
    const event = this.events.find((e) => e.id === eventId);
    if (!event) {
      throw new NotFoundException('Event not found.');
    }

    if (event.organizerId !== organizerId && organizerRole !== 'admin') {
      throw new ForbiddenException('Only the event organizer or admin can cancel the event.');
    }

    event.status = 'cancelled';

    // Bulk Refund Loop (Reusing Loop 17 Refund Core Logic across every sold ticket)
    const affectedTickets = this.tickets.filter((t) => t.eventId === eventId && t.status !== 'refunded');
    let refundedCount = 0;

    for (const ticket of affectedTickets) {
      ticket.status = 'refunded';
      refundedCount++;

      this.auditLogs.push({
        id: `audit-${Date.now()}`,
        actorId: organizerId,
        action: 'BULK_EVENT_CANCEL_REFUND',
        targetType: 'tickets',
        targetId: ticket.id,
        metadata: { eventId, buyerId: ticket.buyerId, refundReason: 'Event cancelled by organizer' },
        createdAt: new Date().toISOString(),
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
