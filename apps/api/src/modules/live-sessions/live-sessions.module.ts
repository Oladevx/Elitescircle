import { Module } from '@nestjs/common';
import { LiveSessionsController } from './live-sessions.controller';
import { LiveSessionsService } from './live-sessions.service';
import { LiveKitService } from './livekit.service';

@Module({
  controllers: [LiveSessionsController],
  providers: [LiveSessionsService, LiveKitService],
  exports: [LiveSessionsService, LiveKitService],
})
export class LiveSessionsModule {}
