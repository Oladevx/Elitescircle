import { Module } from '@nestjs/common';
import { AiPrayerSermonController } from './ai-prayer-sermon.controller';
import { AiPrayerSermonService } from './ai-prayer-sermon.service';

@Module({
  controllers: [AiPrayerSermonController],
  providers: [AiPrayerSermonService],
  exports: [AiPrayerSermonService],
})
export class AiPrayerSermonModule {}
