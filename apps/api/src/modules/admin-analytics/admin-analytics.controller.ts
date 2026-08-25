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
import { RolesGuard } from '../../shared/guards/roles.guard';
import { Roles } from '../../shared/decorators/roles.decorator';
import { extractUserRole } from '../../shared/auth/get-user-role';

@ApiTags('admin-analytics')
@ApiBearerAuth()
@UseGuards(SupabaseJwtGuard, RolesGuard)
@Roles('admin')
@Controller('analytics/admin')
export class AdminAnalyticsController {
  constructor(private readonly adminAnalyticsService: AdminAnalyticsService) {}

  @Get()
  @ApiOperation({ summary: 'Platform-wide analytics (admins only)' })
  async getPlatformAnalytics(@Request() req: any) {
    const userId = req.user!.id;
    const userRole = extractUserRole(req.user);
    return this.adminAnalyticsService.getPlatformAnalytics(userId, userRole);
  }

  @Post('rollup')
  @ApiOperation({ summary: 'Run platform analytics rollup job (admins only)' })
  async runPlatformRollup(@Request() req: any) {
    const userId = req.user!.id;
    const userRole = extractUserRole(req.user);
    return this.adminAnalyticsService.runPlatformRollup(userId, userRole);
  }
}
