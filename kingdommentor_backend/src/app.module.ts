import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { StorageController } from './storage/storage.controller';
import { StorageService } from './storage/storage.service';
import { ProgramsController } from './programs/programs.controller';
import { ProgramsService } from './programs/programs.service';
import { PaymentsController } from './payments/payments.controller';
import { PaymentsService } from './payments/payments.service';
import { CommunityController } from './community/community.controller';
import { CommunityService } from './community/community.service';
import { MediaController } from './media/media.controller';
import { MediaService } from './media/media.service';
import { CertificatesController } from './certificates/certificates.controller';
import { CertificatesService } from './certificates/certificates.service';
import { BookingController } from './booking/booking.controller';
import { BookingService } from './booking/booking.service';
import { LiveController } from './live/live.controller';
import { LiveService } from './live/live.service';
import { PrayerController } from './prayer/prayer.controller';
import { PrayerService } from './prayer/prayer.service';
import { StoreController } from './store/store.controller';
import { StoreService } from './store/store.service';
import { EventsController } from './events/events.controller';
import { EventsService } from './events/events.service';
import { NotificationsController } from './notifications/notifications.controller';
import { NotificationsService } from './notifications/notifications.service';
import { AnalyticsController } from './analytics/analytics.controller';
import { AnalyticsService } from './analytics/analytics.service';
import { AiController } from './ai/ai.controller';
import { AiService } from './ai/ai.service';

@Module({
  imports: [
    ConfigModule.forRoot({
      isGlobal: true,
    }),
  ],
  controllers: [
    StorageController,
    ProgramsController,
    PaymentsController,
    CommunityController,
    MediaController,
    CertificatesController,
    BookingController,
    LiveController,
    PrayerController,
    StoreController,
    EventsController,
    NotificationsController,
    AnalyticsController,
    AiController,
  ],
  providers: [
    StorageService,
    ProgramsService,
    PaymentsService,
    CommunityService,
    MediaService,
    CertificatesService,
    BookingService,
    LiveService,
    PrayerService,
    StoreService,
    EventsService,
    NotificationsService,
    AnalyticsService,
    AiService,
  ],
})
export class AppModule {}
