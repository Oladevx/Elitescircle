import { Injectable, NotFoundException } from '@nestjs/common';
import { SendNotificationDto } from './dto/send-notification.dto';
import { RegisterFcmTokenDto } from './dto/register-fcm-token.dto';

@Injectable()
export class NotificationsService {
  private notifications: any[] = [];
  private fcmTokens: Map<string, string> = new Map();
  private auditLogs: any[] = [];

  constructor() {
    // Seed default demo notifications
    this.notifications.push(
      {
        id: 'notif-101',
        userId: 'demo-user-id',
        type: 'ENROLLMENT_COMPLETED',
        title: '🎉 Enrollment Confirmed!',
        body: 'Welcome to Executive Kingdom Leadership Cohort. Your orientation starts on Monday.',
        channels: ['in_app', 'email', 'fcm_push'],
        deliveryStatus: 'delivered',
        isRead: false,
        data: { programId: 'prog-1' },
        createdAt: new Date(Date.now() - 3600000 * 2).toISOString(),
      },
      {
        id: 'notif-102',
        userId: 'demo-user-id',
        type: 'BOOKING_CONFIRMED',
        title: '📅 1-on-1 Consultation Booked',
        body: 'Consultation session with Dr. Sarah Vance confirmed for Thursday at 10:00 AM.',
        channels: ['in_app', 'email'],
        deliveryStatus: 'delivered',
        isRead: true,
        data: { bookingId: 'b-101' },
        createdAt: new Date(Date.now() - 86400000 * 1).toISOString(),
      },
    );
  }

  // Central Domain Event Consumer for Loops 6–33
  async handleDomainEvent(eventType: string, payload: any) {
    let title = 'Notification';
    let body = 'You have a new update.';
    let userId = payload.userId || payload.studentId || payload.buyerId || 'demo-user-id';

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
    const notification = {
      id: `notif-${Date.now()}`,
      userId: dto.userId,
      type: dto.type,
      title: dto.title,
      body: dto.body,
      channels: dto.channels || ['in_app', 'email'],
      deliveryStatus: 'delivered',
      isRead: false,
      data: dto.data || {},
      createdAt: new Date().toISOString(),
    };

    this.notifications.unshift(notification);

    // Dispatch Simulated Multi-Channel Handlers
    this.dispatchInApp(notification);
    this.dispatchFcmPush(notification);
    this.dispatchEmail(notification);
    this.dispatchSms(notification);

    this.auditLogs.push({
      id: `audit-${Date.now()}`,
      actorId: dto.userId,
      action: 'DISPATCH_MULTI_CHANNEL_NOTIFICATION',
      targetType: 'notifications',
      targetId: notification.id,
      metadata: { type: dto.type, channels: notification.channels },
      createdAt: new Date().toISOString(),
    });

    return notification;
  }

  async registerFcmToken(userId: string, dto: RegisterFcmTokenDto) {
    this.fcmTokens.set(userId, dto.fcmToken);
    return {
      userId,
      fcmToken: dto.fcmToken,
      message: 'FCM push device token registered successfully.',
    };
  }

  async getUserNotifications(userId: string) {
    const userNotifs = this.notifications.filter((n) => n.userId === userId);
    const unreadCount = userNotifs.filter((n) => !n.isRead).length;

    return {
      unreadCount,
      notifications: userNotifs,
    };
  }

  async markAsRead(userId: string, notificationId?: string) {
    if (notificationId) {
      const notif = this.notifications.find((n) => n.id === notificationId && n.userId === userId);
      if (!notif) throw new NotFoundException('Notification not found.');
      notif.isRead = true;
    } else {
      // Mark all as read
      this.notifications
        .filter((n) => n.userId === userId)
        .forEach((n) => (n.isRead = true));
    }

    return { message: 'Notifications marked as read.' };
  }

  private dispatchInApp(n: any) {
    // In-App channel already saved to notifications array
  }

  private dispatchFcmPush(n: any) {
    // Simulated FCM Push Dispatch via Firebase Messaging SDK
  }

  private dispatchEmail(n: any) {
    // Simulated Transactional Template Email Dispatch
  }

  private dispatchSms(n: any) {
    // Abstracted SMS Provider Dispatch Interface (Twilio/AWS SNS)
  }
}
