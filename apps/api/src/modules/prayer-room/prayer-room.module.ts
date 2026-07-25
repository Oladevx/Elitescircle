import { Module } from '@nestjs/common';
import { PrayerRoomController } from './prayer-room.controller';
import { PrayerRoomService } from './prayer-room.service';

@Module({
  controllers: [PrayerRoomController],
  providers: [PrayerRoomService],
  exports: [PrayerRoomService],
})
export class PrayerRoomModule {}
