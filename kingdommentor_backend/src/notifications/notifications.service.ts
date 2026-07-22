import { Injectable, BadRequestException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';

@Injectable()
export class NotificationsService {
  private supabase: SupabaseClient;

  constructor(private configService: ConfigService) {
    const url = this.configService.get<string>('SUPABASE_URL') || 'https://placeholder.supabase.co';
    const serviceKey = this.configService.get<string>('SUPABASE_SERVICE_ROLE_KEY') || 'placeholder-service-key';
    this.supabase = createClient(url, serviceKey);
  }

  async registerFcmToken(userId: string, deviceToken: string, platform: string = 'web') {
    const { error } = await this.supabase
      .from('fcm_device_tokens')
      .upsert(
        { user_id: userId, device_token: deviceToken, platform, last_used_at: new Date().toISOString() },
        { onConflict: 'device_token' },
      );

    if (error) {
      throw new BadRequestException('Failed to register FCM device token');
    }

    return { registered: true };
  }

  async dispatchNotification(userId: string, type: string, title: string, body: string, deepLink?: string) {
    // 1. Fetch user preferences
    const { data: prefs } = await this.supabase
      .from('user_notification_preferences')
      .select('*')
      .eq('user_id', userId)
      .maybeSingle();

    // 2. Insert In-App Alert
    await this.supabase.rpc('create_in_app_notification', {
      p_user_id: userId,
      p_type: type,
      p_title: title,
      p_body: body,
      p_deep_link: deepLink,
    });

    const isPushEnabled = prefs ? prefs.push_enabled : true;
    const isEmailEnabled = prefs ? prefs.email_enabled : true;

    return {
      dispatched: true,
      channelsSent: {
        inApp: true,
        push: isPushEnabled,
        email: isEmailEnabled,
      },
    };
  }
}
