import { Injectable, BadRequestException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';

@Injectable()
export class CommunityService {
  private supabase: SupabaseClient;

  constructor(private configService: ConfigService) {
    const url = this.configService.get<string>('SUPABASE_URL') || 'https://placeholder.supabase.co';
    const serviceKey = this.configService.get<string>('SUPABASE_SERVICE_ROLE_KEY') || 'placeholder-service-key';
    this.supabase = createClient(url, serviceKey);
  }

  async reportContent(reporterId: string, postId: string, reason: string) {
    const { data, error } = await this.supabase
      .from('community_post_reports')
      .insert({
        reporter_id: reporterId,
        post_id: postId,
        reason,
        status: 'pending',
      })
      .select()
      .single();

    if (error) {
      throw new BadRequestException(`Report failed: ${error.message}`);
    }

    return data;
  }
}
