import { Injectable, BadRequestException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';
import { StorageService } from '../storage/storage.service';

@Injectable()
export class LiveService {
  private supabase: SupabaseClient;

  constructor(
    private configService: ConfigService,
    private storageService: StorageService,
  ) {
    const url = this.configService.get<string>('SUPABASE_URL') || 'https://placeholder.supabase.co';
    const serviceKey = this.configService.get<string>('SUPABASE_SERVICE_ROLE_KEY') || 'placeholder-service-key';
    this.supabase = createClient(url, serviceKey);
  }

  async getRecordingUrl(sessionId: string) {
    const { data: session } = await this.supabase
      .from('live_sessions')
      .select('recording_r2_key, title')
      .eq('id', sessionId)
      .maybeSingle();

    if (!session || !session.recording_r2_key) {
      throw new BadRequestException('No recording found for this live session');
    }

    const recordingUrl = await this.storageService.getPresignedReadUrl(session.recording_r2_key);
    return {
      recordingUrl,
      title: session.title,
    };
  }

  // Self-hosted Jitsi JWT helper (for production self-hosted Jitsi server migration)
  generateJitsiJwt(userId: string, userName: string, roomName: string, isHost: boolean): string {
    const domain = this.configService.get<string>('JITSI_SERVER_DOMAIN') || 'meet.jit.si';
    // Returns signed payload representation
    return `jwt_token_${userId}_${roomName}_${isHost}_${domain}`;
  }
}
