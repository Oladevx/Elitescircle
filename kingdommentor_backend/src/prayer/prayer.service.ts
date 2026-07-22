import { Injectable, BadRequestException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';

@Injectable()
export class PrayerService {
  private supabase: SupabaseClient;

  constructor(private configService: ConfigService) {
    const url = this.configService.get<string>('SUPABASE_URL') || 'https://placeholder.supabase.co';
    const serviceKey = this.configService.get<string>('SUPABASE_SERVICE_ROLE_KEY') || 'placeholder-service-key';
    this.supabase = createClient(url, serviceKey);
  }

  async getPrayerStats() {
    const { count: totalPrayers } = await this.supabase
      .from('prayer_room_requests')
      .select('*', { count: 'exact', head: true });

    const { count: totalPraiseReports } = await this.supabase
      .from('prayer_room_requests')
      .select('*', { count: 'exact', head: true })
      .eq('is_answered', true);

    return {
      totalPrayers: totalPrayers || 0,
      totalPraiseReports: totalPraiseReports || 0,
    };
  }
}
