import { Module } from '@nestjs/common';
import { CallsController } from './calls.controller';
import { CallsService } from './calls.service';
import { LiveSessionsModule } from '../live-sessions/live-sessions.module';
import { NotificationsModule } from '../notifications/notifications.module';

@Module({
  imports: [LiveSessionsModule, NotificationsModule],
  controllers: [CallsController],
  providers: [CallsService],
  exports: [CallsService],
})
export class CallsModule {}
