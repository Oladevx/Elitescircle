import {
  Controller,
  Get,
  Post,
  Request,
} from '@nestjs/common';
import { AdminAnalyticsService } from './admin-analytics.service';

@Controller('analytics/admin')
export class AdminAnalyticsController {
  constructor(private readonly adminAnalyticsService: AdminAnalyticsService) {}

  @Get()
  async getPlatformAnalytics(@Request() req: any) {
    const userId = req.user?.id || 'admin-1';
    const userRole = req.user?.role || 'admin';
    return this.adminAnalyticsService.getPlatformAnalytics(userId, userRole);
  }

  @Post('rollup')
  async runPlatformRollup(@Request() req: any) {
    const userId = req.user?.id || 'admin-1';
    const userRole = req.user?.role || 'admin';
    return this.adminAnalyticsService.runPlatformRollup(userId, userRole);
  }
}
