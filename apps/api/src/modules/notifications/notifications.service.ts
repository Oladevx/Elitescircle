import { Injectable, Logger, NotFoundException, ServiceUnavailableException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';
import * as admin from 'firebase-admin';
import { SendNotificationDto } from './dto/send-notification.dto';
import { RegisterFcmTokenDto } from './dto/register-fcm-token.dto';

interface NotificationRow {
  id: string;
  user_id: string;
  type: string;
  title: string;
  body: string;
  channels: string[];
  delivery_status: string;
  is_read: boolean;
  data: Record<string, any>;
  created_at: string;
}

@Injectable()
export class NotificationsService {
  private readonly logger = new Logger(NotificationsService.name);
  private supabase: SupabaseClient;
  private firebaseApp: admin.app.App | null = null;

  constructor(private readonly configService: ConfigService) {
    this.supabase = createClient(
      this.configService.get<string>('SUPABASE_URL', ''),
      this.configService.get<string>('SUPABASE_SERVICE_ROLE_KEY', ''),
    );

    const serviceAccountJson = this.configService.get<string>(
      'FIREBASE_SERVICE_ACCOUNT_JSON',
      '',
    );
    if (serviceAccountJson) {
      try {
        const credential = admin.credential.cert(
          JSON.parse(serviceAccountJson),
        );
        this.firebaseApp =
          admin.apps.find((a) => a?.name === 'elitescircle') ??
          admin.initializeApp({ credential }, 'elitescircle');
        this.logger.log('Firebase Admin SDK initialized (FCM push enabled).');
      } catch (err) {
        this.logger.error(
          'FIREBASE_SERVICE_ACCOUNT_JSON is set but invalid; push disabled.',
          err instanceof Error ? err.message : String(err),
        );
      }
    } else {
      this.logger.warn(
        'FIREBASE_SERVICE_ACCOUNT_JSON not set — FCM push dispatch disabled (in-app/email/SMS unaffected).',
      );
    }
  }

  // Central Domain Event Consumer for Loops 6–33
  async handleDomainEvent(eventType: string, payload: any) {
    let title = 'Notification';
    let body = 'You have a new update.';
    const userId = payload.userId || payload.studentId || payload.buyerId;

    switch (eventType) {
      case 'ENROLLMENT_COMPLETED':
        title = '🎉 Cohort Enrollment Confirmed';
        body = `You are officially enrolled in program #${payload.programId}.`;
        break;
      case 'PAYMENT_SUCCESSFUL':
        title = '💳 Payment Successful';
        body = `Payment of \$${((payload.amountCents || 0) / 100).toFixed(2)} processed cleanly.`;
        break;
      case 'VERIFICATION_SUBMITTED':
        title = '🛡️ Mentor Identity Verification';
        body = 'Your mentor KYC verification documents have been received and are under review.';
        break;
      case 'SUBMISSION_GRADED':
        title = '📝 Assignment Graded';
        body = `Your assignment for week #${payload.weekNumber || 1} has been reviewed and graded.`;
        break;
      case 'BOOKING_CONFIRMED':
        title = '📅 Consultation Booking Confirmed';
        body = 'Your 1-on-1 mentor consultation slot has been reserved.';
        break;
      case 'LIVE_SESSION_STARTED':
        title = '🔴 Live Video Session Started';
        body = 'Host mentor has started the live Jitsi cohort session. Click to join.';
        break;
      case 'EVENT_TICKET_PURCHASED':
        title = '🎟️ Event Pass Issued';
        body = `Your digital entry pass for ${payload.eventTitle || 'Conference'} is ready in your wallet.`;
        break;
      case 'DIGITAL_PRODUCT_PURCHASED':
        title = '📚 Digital Product Unlocked';
        body = 'Permanent download entitlement added to your digital product library.';
        break;
      case 'RECORDING_FAILED':
        title = '⚠️ Session Recording Failure Alert';
        body = 'Recording stream was interrupted mid-session. Mentor host alerted.';
        break;
      case 'REPORT_FILED':
        title = '🚩 Content Report Logged';
        body = 'Your report has been queued for admin review per Loop 26 safety rules.';
        break;
    }

    return this.sendNotification({
      userId,
      type: eventType,
      title,
      body,
      channels: ['in_app', 'email', 'fcm_push'],
      data: payload,
    });
  }

  async sendNotification(dto: SendNotificationDto) {
    const channels = dto.channels || ['in_app', 'email'];

    const { data, error } = await this.supabase
      .from('notifications')
      .insert({
        user_id: dto.userId,
        type: dto.type,
        title: dto.title,
        body: dto.body,
        channels,
        delivery_status: 'pending',
        data: dto.data || {},
      })
      .select('*')
      .single();

    if (error) {
      this.logger.error(`Failed to persist notification: ${error.message}`);
      throw new ServiceUnavailableException('Could not create notification.');
    }

    const notification = data as NotificationRow;

    // Persisted in-app channel is delivered the moment the row exists.
    let deliveryStatus: 'delivered' | 'failed' = 'delivered';
    const results: Record<string, string> = { in_app: 'delivered' };

    if (channels.includes('fcm_push')) {
      results.fcm_push = await this.dispatchFcmPush(dto.userId, notification);
      // Reflect the real FCM outcome: a failed push stays failed (do not mask as delivered).
      if (results.fcm_push === 'failed') deliveryStatus = 'failed';
    }
    if (channels.includes('email')) {
      results.email = this.dispatchEmail(notification);
    }
    if (channels.includes('sms')) {
      results.sms = this.dispatchSms(notification);
    }

    await this.supabase
      .from('notifications')
      .update({ delivery_status: deliveryStatus })
      .eq('id', notification.id);

    this.logger.log(
      `Notification ${notification.id} (${dto.type}) dispatched: ${JSON.stringify(results)}`,
    );

    return {
      id: notification.id,
      userId: dto.userId,
      type: dto.type,
      title: dto.title,
      body: dto.body,
      channels,
      deliveryStatus,
      isRead: false,
      data: dto.data || {},
      createdAt: notification.created_at,
    };
  }

  async registerFcmToken(userId: string, dto: RegisterFcmTokenDto) {
    const { error } = await this.supabase.from('fcm_tokens').upsert(
      {
        user_id: userId,
        fcm_token: dto.fcmToken,
        device_type: dto.deviceType || 'web',
        updated_at: new Date().toISOString(),
      },
      { onConflict: 'fcm_token' },
    );

    if (error) {
      this.logger.error(`FCM token registration failed: ${error.message}`);
      throw new ServiceUnavailableException('Could not register FCM token.');
    }

    return {
      userId,
      fcmToken: dto.fcmToken,
      message: 'FCM push device token registered successfully.',
    };
  }

  async getUserNotifications(userId: string) {
    const { data, error } = await this.supabase
      .from('notifications')
      .select('*')
      .eq('user_id', userId)
      .order('created_at', { ascending: false })
      .limit(100);

    if (error) {
      this.logger.error(`Failed to load notifications: ${error.message}`);
      throw new ServiceUnavailableException('Could not load notifications.');
    }

    const rows = (data || []) as NotificationRow[];
    const unreadCount = rows.filter((n) => !n.is_read).length;

    return {
      unreadCount,
      notifications: rows.map((n) => ({
        id: n.id,
        userId: n.user_id,
        type: n.type,
        title: n.title,
        body: n.body,
        channels: n.channels,
        deliveryStatus: n.delivery_status,
        isRead: n.is_read,
        data: n.data,
        createdAt: n.created_at,
      })),
    };
  }

  async markAsRead(userId: string, notificationId?: string) {
    if (notificationId) {
      const { data, error } = await this.supabase
        .from('notifications')
        .update({ is_read: true })
        .eq('id', notificationId)
        .eq('user_id', userId)
        .select('id')
        .maybeSingle();

      if (error) {
        throw new ServiceUnavailableException('Could not update notification.');
      }
      if (!data) throw new NotFoundException('Notification not found.');
    } else {
      const { error } = await this.supabase
        .from('notifications')
        .update({ is_read: true })
        .eq('user_id', userId)
        .eq('is_read', false);

      if (error) {
        throw new ServiceUnavailableException('Could not update notifications.');
      }
    }

    return { message: 'Notifications marked as read.' };
  }

  /**
   * Real FCM push via Firebase Admin SDK. Respects per-user channel_push
   * notification preferences (defaults to allowed when no preference row).
   * Returns 'delivered', 'skipped' (no token / prefs off / SDK disabled) or 'failed'.
   */
  private async dispatchFcmPush(
    userId: string,
    notification: NotificationRow,
  ): Promise<string> {
    if (!this.firebaseApp) return 'skipped';

    const prefsAllowed = await this.isPushAllowed(userId, notification.type);
    if (!prefsAllowed) return 'skipped';

    const { data: tokens, error } = await this.supabase
      .from('fcm_tokens')
      .select('fcm_token')
      .eq('user_id', userId);

    if (error || !tokens?.length) return 'skipped';

    const message: admin.messaging.MulticastMessage = {
      tokens: tokens.map((t: any) => t.fcm_token),
      notification: {
        title: notification.title,
        body: notification.body,
      },
      data: Object.fromEntries(
        Object.entries({ type: notification.type, ...notification.data }).map(
          ([k, v]) => [k, String(v ?? '')],
        ),
      ),
    };

    try {
      const response = await admin.messaging().sendEachForMulticast(message);
      if (response.failureCount > 0) {
        this.logger.warn(
          `FCM push partial failure for user ${userId}: ${response.failureCount}/${tokens.length} failed`,
        );
        // Prune tokens that are permanently invalid so the registry stays clean.
        const invalid = response.responses
          .filter((r) => !r.success && r.error?.code === 'messaging/registration-token-not-registered')
          .map((_, i) => message.tokens[i]);
        if (invalid.length) {
          await this.supabase.from('fcm_tokens').delete().in('fcm_token', invalid);
        }
      }
      return response.successCount > 0 ? 'delivered' : 'failed';
    } catch (err) {
      this.logger.error(
        `FCM push dispatch error: ${err instanceof Error ? err.message : String(err)}`,
      );
      return 'failed';
    }
  }

  /** Map a notification type to its preference category; default transactional. */
  private preferenceCategoryFor(type: string): string {
    if (type === 'LIVE_SESSION_STARTED') return 'session_reminders';
    if (type === 'REPORT_FILED' || type === 'RECORDING_FAILED') return 'announcements';
    return 'transactional';
  }

  private async isPushAllowed(userId: string, type: string): Promise<boolean> {
    const category = this.preferenceCategoryFor(type);
    const { data } = await this.supabase
      .from('notification_preferences')
      .select('channel_push')
      .eq('user_id', userId)
      .eq('category', category)
      .maybeSingle();

    // Absent preference row means the DB default (opt-in) applies.
    return data ? data.channel_push === true : true;
  }

  private dispatchEmail(n: NotificationRow): string {
    // Transactional email provider (Resend/SES) integration pending —
    // the notification row is persisted and visible in-app regardless.
    this.logger.debug(`Email dispatch pending provider integration: ${n.id}`);
    return 'skipped';
  }

  private dispatchSms(n: NotificationRow): string {
    // SMS provider (Twilio/AWS SNS) integration pending.
    this.logger.debug(`SMS dispatch pending provider integration: ${n.id}`);
    return 'skipped';
  }
}
