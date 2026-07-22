import { Injectable, BadRequestException, NotFoundException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';

@Injectable()
export class EventsService {
  private supabase: SupabaseClient;

  constructor(private configService: ConfigService) {
    const url = this.configService.get<string>('SUPABASE_URL') || 'https://placeholder.supabase.co';
    const serviceKey = this.configService.get<string>('SUPABASE_SERVICE_ROLE_KEY') || 'placeholder-service-key';
    this.supabase = createClient(url, serviceKey);
  }

  async validateTicketQr(qrCodeToken: string) {
    const { data: ticket, error } = await this.supabase
      .from('event_tickets')
      .select('*, kingdom_events(*), event_ticket_tiers(*), profiles:attendee_id(*)')
      .eq('qr_code_token', qrCodeToken.toUpperCase())
      .maybeSingle();

    if (error || !ticket) {
      throw new NotFoundException('Invalid ticket QR code token');
    }

    return {
      isValid: ticket.status === 'valid',
      qrCodeToken: ticket.qr_code_token,
      status: ticket.status,
      attendeeName: ticket.profiles?.full_name,
      eventTitle: ticket.kingdom_events?.title,
      tierName: ticket.event_ticket_tiers?.tier_name,
      checkedInAt: ticket.checked_in_at,
    };
  }
}
