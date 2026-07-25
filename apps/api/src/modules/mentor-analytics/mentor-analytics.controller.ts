import {
  Controller,
  Get,
  Post,
  Query,
  Request,
} from '@nestjs/common';
import { MentorAnalyticsService } from './mentor-analytics.service';
import { GetAnalyticsDto } from './dto/get-analytics.dto';

@Controller('analytics/mentor')
export class MentorAnalyticsController {
  constructor(private readonly mentorAnalyticsService: MentorAnalyticsService) {}

  @Get()
  async getMentorAnalytics(
    @Request() req: any,
    @Query() dto: GetAnalyticsDto,
  ) {
    const userId = req.user?.id || 'mentor-1';
    const userRole = req.user?.role || 'mentor';
    return this.mentorAnalyticsService.getMentorAnalytics(userId, userRole, dto);
  }

  @Post('rollup')
  async runDailyRollup(@Request() req: any) {
    const userId = req.user?.id || 'mentor-1';
    const userRole = req.user?.role || 'mentor';
    return this.mentorAnalyticsService.runDailyRollup(userId, userRole);
  }
}
