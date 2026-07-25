import { Injectable } from '@nestjs/common';
import { NotificationCategory, UpdatePreferencesDto } from './dto/update-preferences.dto';

@Injectable()
export class NotificationPreferencesService {
  private userPreferencesMap: Map<string, any[]> = new Map();
  private auditLogs: any[] = [];

  async getUserPreferences(userId: string) {
    if (!this.userPreferencesMap.has(userId)) {
      this.userPreferencesMap.set(userId, this.getDefaultPreferences(userId));
    }
    return this.userPreferencesMap.get(userId);
  }

  async updateUserPreferences(userId: string, dto: UpdatePreferencesDto) {
    let currentPrefs = await this.getUserPreferences(userId);
    let enforcedWarning = false;

    const updatedPrefs = dto.preferences.map((p) => {
      // MANDATORY TRANSACTIONAL RULE (Server-Side Enforced)
      if (p.category === NotificationCategory.TRANSACTIONAL) {
        if (!p.channelInApp || !p.channelEmail) {
          enforcedWarning = true;
        }
        return {
          ...p,
          channelInApp: true, // Non-optional
          channelEmail: true, // Non-optional
          isMandatory: true,
        };
      }
      return {
        ...p,
        isMandatory: false,
      };
    });

    this.userPreferencesMap.set(userId, updatedPrefs);

    this.auditLogs.push({
      id: `audit-${Date.now()}`,
      actorId: userId,
      action: 'UPDATE_NOTIFICATION_PREFERENCES',
      targetType: 'notification_preferences',
      targetId: userId,
      metadata: { enforcedTransactionalProtection: enforcedWarning },
      createdAt: new Date().toISOString(),
    });

    return {
      userId,
      preferences: updatedPrefs,
      enforcedWarning: enforcedWarning
        ? '⚠️ Transactional notifications (payment receipts & security alerts) are mandatory and remain enabled on In-App and Email channels per platform policy.'
        : null,
      message: 'Notification channel preferences saved.',
    };
  }

  private getDefaultPreferences(userId: string) {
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
