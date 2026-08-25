import {
  Controller,
  Get,
  Post,
  Query,
  Request,
  UseGuards,
} from '@nestjs/common';
import { ApiTags, ApiBearerAuth } from '@nestjs/swagger';
import { MentorAnalyticsService } from './mentor-analytics.service';
import { GetAnalyticsDto } from './dto/get-analytics.dto';
import { SupabaseJwtGuard } from '../auth/guards/supabase-jwt.guard';

@ApiTags('mentor-analytics')
@ApiBearerAuth()
@UseGuards(SupabaseJwtGuard)
@Controller('analytics/mentor')
export class MentorAnalyticsController {
  constructor(private readonly mentorAnalyticsService: MentorAnalyticsService) {}

  @Get()
  async getMentorAnalytics(
    @Request() req: any,
    @Query() dto: GetAnalyticsDto,
  ) {
    const userId = req.user!.id;
    const userRole = req.user?.role || 'mentor';
    return this.mentorAnalyticsService.getMentorAnalytics(userId, userRole, dto);
  }

  @Post('rollup')
  async runDailyRollup(@Request() req: any) {
    const userId = req.user!.id;
    const userRole = req.user?.role || 'mentor';
    return this.mentorAnalyticsService.runDailyRollup(userId, userRole);
  }
}
