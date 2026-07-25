import { Module } from '@nestjs/common';
import { SessionRecordingController } from './session-recording.controller';
import { SessionRecordingService } from './session-recording.service';

@Module({
  controllers: [SessionRecordingController],
  providers: [SessionRecordingService],
  exports: [SessionRecordingService],
})
export class SessionRecordingModule {}
