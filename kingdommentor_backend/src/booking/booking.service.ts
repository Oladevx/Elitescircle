import { Injectable, BadRequestException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';

@Injectable()
export class BookingService {
  private supabase: SupabaseClient;

  constructor(private configService: ConfigService) {
    const url = this.configService.get<string>('SUPABASE_URL') || 'https://placeholder.supabase.co';
    const serviceKey = this.configService.get<string>('SUPABASE_SERVICE_ROLE_KEY') || 'placeholder-service-key';
    this.supabase = createClient(url, serviceKey);
  }

  async getAvailableSlots(mentorId: string, dateStr: string) {
    // 1. Fetch mentor availability schedules
    const { data: schedules } = await this.supabase
      .from('mentor_availability_schedules')
      .select('*')
      .eq('mentor_id', mentorId)
      .eq('is_active', true);

    if (!schedules || schedules.length === 0) {
      return { availableSlots: [] };
    }

    // 2. Fetch existing bookings for that date
    const dayStart = new Date(`${dateStr}T00:00:00.000Z`);
    const dayEnd = new Date(`${dateStr}T23:59:59.999Z`);

    const { data: bookings } = await this.supabase
      .from('consultation_bookings')
      .select('start_time, end_time, status, hold_expires_at')
      .eq('mentor_id', mentorId)
      .gte('start_time', dayStart.toISOString())
      .lte('end_time', dayEnd.toISOString());

    // Filter active bookings (confirmed or valid held)
    const activeBookings = (bookings || []).filter((b) => {
      if (b.status === 'confirmed') return true;
      if (b.status === 'held' && b.hold_expires_at && new Date(b.hold_expires_at) > new Date()) return true;
      return false;
    });

    return {
      date: dateStr,
      mentorId,
      schedules,
      activeBookings,
    };
  }
}
