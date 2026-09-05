import { Injectable, ServiceUnavailableException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';
import { NotificationCategory, UpdatePreferencesDto } from './dto/update-preferences.dto';

interface PreferenceRow {
  category: string;
  channel_in_app: boolean;
  channel_email: boolean;
  channel_push: boolean;
  channel_sms: boolean;
}

@Injectable()
export class NotificationPreferencesService {
  private supabase: SupabaseClient;

  constructor(private readonly configService: ConfigService) {
    this.supabase = createClient(
      this.configService.get<string>('SUPABASE_URL', ''),
      this.configService.get<string>('SUPABASE_SERVICE_ROLE_KEY', ''),
    );
  }

  async getUserPreferences(userId: string) {
    const { data, error } = await this.supabase
      .from('notification_preferences')
      .select('*')
      .eq('user_id', userId);

    if (error) {
      throw new ServiceUnavailableException(
        `Could not load notification preferences: ${error.message}`,
      );
    }

    const rows = (data || []) as (PreferenceRow & { is_mandatory?: boolean })[];

    // Defaults for categories the user hasn't customized yet.
    const existing = new Set(rows.map((r) => r.category));
    const defaults = this.getDefaultPreferences().filter(
      (d) => !existing.has(d.category),
    );

    return [...rows.map((r) => this.toPreference(r, r.category === NotificationCategory.TRANSACTIONAL)), ...defaults];
  }

  async updateUserPreferences(userId: string, dto: UpdatePreferencesDto) {
    let enforcedWarning = false;

    const rows = dto.preferences.map((p) => {
      // MANDATORY TRANSACTIONAL RULE (Server-Side Enforced)
      if (p.category === NotificationCategory.TRANSACTIONAL) {
        if (!p.channelInApp || !p.channelEmail) {
          enforcedWarning = true;
        }
        return {
          user_id: userId,
          category: p.category,
          channel_in_app: true, // Non-optional
          channel_email: true, // Non-optional
          channel_push: p.channelPush ?? true,
          channel_sms: p.channelSms ?? false,
        };
      }
      return {
        user_id: userId,
        category: p.category,
        channel_in_app: p.channelInApp ?? true,
        channel_email: p.channelEmail ?? true,
        channel_push: p.channelPush ?? true,
        channel_sms: p.channelSms ?? false,
      };
    });

    const { error } = await this.supabase
      .from('notification_preferences')
      .upsert(rows, { onConflict: 'user_id,category' });

    if (error) {
      throw new ServiceUnavailableException(
        `Could not save notification preferences: ${error.message}`,
      );
    }

    await this.supabase.from('audit_logs').insert({
      actor_id: userId,
      action: 'UPDATE_NOTIFICATION_PREFERENCES',
      target_type: 'notification_preferences',
      target_id: userId,
      metadata: { enforcedTransactionalProtection: enforcedWarning },
    });

    const preferences = await this.getUserPreferences(userId);

    return {
      userId,
      preferences,
      enforcedWarning: enforcedWarning
        ? '⚠️ Transactional notifications (payment receipts & security alerts) are mandatory and remain enabled on In-App and Email channels per platform policy.'
        : null,
      message: 'Notification channel preferences saved.',
    };
  }

  private toPreference(row: PreferenceRow, isMandatory: boolean) {
    return {
      category: row.category,
      channelInApp: row.channel_in_app,
      channelEmail: row.channel_email,
      channelPush: row.channel_push,
      channelSms: row.channel_sms,
      isMandatory,
    };
  }

  private getDefaultPreferences() {
    return [
      {
        category: NotificationCategory.TRANSACTIONAL,
        channelInApp: true,
        channelEmail: true,
        channelPush: true,
        channelSms: false,
        isMandatory: true,
      },
      {
        category: NotificationCategory.ANNOUNCEMENTS,
        channelInApp: true,
        channelEmail: true,
        channelPush: true,
        channelSms: false,
        isMandatory: false,
      },
      {
        category: NotificationCategory.COMMUNITY_ACTIVITY,
        channelInApp: true,
        channelEmail: false,
        channelPush: true,
        channelSms: false,
        isMandatory: false,
      },
      {
        category: NotificationCategory.SESSION_REMINDERS,
        channelInApp: true,
        channelEmail: true,
        channelPush: true,
        channelSms: true,
        isMandatory: false,
      },
      {
        category: NotificationCategory.MARKETING,
        channelInApp: false,
        channelEmail: false,
        channelPush: false,
        channelSms: false,
        isMandatory: false,
      },
    ];
  }
}
