import { Module } from '@nestjs/common';
import { MentorAnalyticsController } from './mentor-analytics.controller';
import { MentorAnalyticsService } from './mentor-analytics.service';

@Module({
  controllers: [MentorAnalyticsController],
  providers: [MentorAnalyticsService],
  exports: [MentorAnalyticsService],
})
export class MentorAnalyticsModule {}
