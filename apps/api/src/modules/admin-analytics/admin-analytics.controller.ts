import {
  Controller,
  Get,
  Post,
  Request,
  UseGuards,
} from '@nestjs/common';
import { ApiTags, ApiBearerAuth, ApiOperation } from '@nestjs/swagger';
import { AdminAnalyticsService } from './admin-analytics.service';
import { SupabaseJwtGuard } from '../auth/guards/supabase-jwt.guard';

@ApiTags('admin-analytics')
@ApiBearerAuth()
@UseGuards(SupabaseJwtGuard)
@Controller('analytics/admin')
export class AdminAnalyticsController {
  constructor(private readonly adminAnalyticsService: AdminAnalyticsService) {}

  @Get()
  async getPlatformAnalytics(@Request() req: any) {
    const userId = req.user!.id;
    const userRole = req.user?.role || 'admin';
    return this.adminAnalyticsService.getPlatformAnalytics(userId, userRole);
  }

  @Post('rollup')
  async runPlatformRollup(@Request() req: any) {
    const userId = req.user!.id;
    const userRole = req.user?.role || 'admin';
    return this.adminAnalyticsService.runPlatformRollup(userId, userRole);
  }
}
