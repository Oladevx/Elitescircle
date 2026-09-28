import { Module } from '@nestjs/common';
import { APP_GUARD } from '@nestjs/core';
import { ConfigModule } from '@nestjs/config';
import { ThrottlerModule, ThrottlerGuard } from '@nestjs/throttler';
import { EventEmitterModule } from '@nestjs/event-emitter';
import { HealthModule } from './modules/health/health.module';
import { AuthModule } from './modules/auth/auth.module';
import { ProfilesModule } from './modules/profiles/profiles.module';
import { MentorshipModule } from './modules/mentorship/mentorship.module';
import { PaymentsModule } from './modules/payments/payments.module';
import { CommunityModule } from './modules/community/community.module';
import { LearningModule } from './modules/learning/learning.module';
import { CertificatesModule } from './modules/certificates/certificates.module';
import { BookingModule } from './modules/booking/booking.module';
import { LiveSessionsModule } from './modules/live-sessions/live-sessions.module';
import { PrayerRoomModule } from './modules/prayer-room/prayer-room.module';
import { StoreModule } from './modules/store/store.module';
import { EventsModule } from './modules/events/events.module';
import { NotificationsModule } from './modules/notifications/notifications.module';
import { AnalyticsModule } from './modules/analytics/analytics.module';
import { AdminModule } from './modules/admin/admin.module';
import { ProgramsModule } from './modules/programs/programs.module';
import { EnrollmentsModule } from './modules/enrollments/enrollments.module';
import { ModerationModule } from './modules/moderation/moderation.module';
import { ContactModule } from './modules/contact/contact.module';
import { CallsModule } from './modules/calls/calls.module';
import { MentorSubscriptionsModule } from './modules/mentor-subscriptions/mentor-subscriptions.module';
import { validateEnv } from './shared/config/env.validation';

@Module({
  imports: [
    // ── Config ─────────────────────────────────────────────
    ConfigModule.forRoot({
      isGlobal: true,
      envFilePath: '.env',
      validate: validateEnv,
    }),

    // ── Rate Limiting ───────────────────────────────────────
    ThrottlerModule.forRoot([
      {
        name: 'short',
        ttl: 1000,      // 1 second
        limit: 20,      // 20 requests per second
      },
      {
        name: 'medium',
        ttl: 60000,     // 1 minute
        limit: 200,
      },
      {
        name: 'long',
        ttl: 3600000,   // 1 hour
        limit: 1000,
      },
    ]),

    // ── Domain Events (internal, no external queue at MVP scale) ──
    EventEmitterModule.forRoot({
      wildcard: false,
      delimiter: '.',
      maxListeners: 20,
      ignoreErrors: false,
    }),

    // ── Feature Modules ─────────────────────────────────────
    HealthModule,
    AuthModule,
    ProfilesModule,
    MentorshipModule,
    ProgramsModule,
    EnrollmentsModule,
    PaymentsModule,
    CommunityModule,
    LearningModule,
    CertificatesModule,
    BookingModule,
    LiveSessionsModule,
    PrayerRoomModule,
    StoreModule,
    EventsModule,
    NotificationsModule,
    AnalyticsModule,
    AdminModule,
    ModerationModule,
    ContactModule,
    CallsModule,
    MentorSubscriptionsModule,
  ],
  providers: [{ provide: APP_GUARD, useClass: ThrottlerGuard }],
})
export class AppModule {}
