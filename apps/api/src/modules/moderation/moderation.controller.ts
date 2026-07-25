import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  Patch,
  Post,
  Request,
} from '@nestjs/common';
import { ModerationService } from './moderation.service';
import { CreateReportDto } from './dto/create-report.dto';
import { ResolveReportDto } from './dto/resolve-report.dto';

@Controller()
export class ModerationController {
  constructor(private readonly moderationService: ModerationService) {}

  @Post('moderation/reports')
  async createReport(@Request() req: any, @Body() dto: CreateReportDto) {
    const userId = req.user?.id || 'demo-user-id';
    return this.moderationService.createReport(userId, dto);
  }

  @Post('moderation/posts/:id/pin')
  async pinPost(@Param('id') id: string, @Request() req: any) {
    const userId = req.user?.id || 'demo-user-id';
    const userRole = req.user?.role || 'mentor';
    return this.moderationService.moderatePost(userId, userRole, id, 'pin');
  }

  @Post('moderation/posts/:id/unpin')
  async unpinPost(@Param('id') id: string, @Request() req: any) {
    const userId = req.user?.id || 'demo-user-id';
    const userRole = req.user?.role || 'mentor';
    return this.moderationService.moderatePost(userId, userRole, id, 'unpin');
  }

  @Delete('moderation/posts/:id')
  async deletePost(@Param('id') id: string, @Request() req: any) {
    const userId = req.user?.id || 'demo-user-id';
    const userRole = req.user?.role || 'mentor';
    return this.moderationService.moderatePost(userId, userRole, id, 'delete');
  }

  @Get('admin/reports')
  async getAdminReportQueue(@Request() req: any) {
    const userRole = req.user?.role || 'admin';
    return this.moderationService.getAdminReportQueue(userRole);
  }

  @Patch('admin/reports/:id/resolve')
  async resolveReport(
    @Param('id') id: string,
    @Request() req: any,
    @Body() dto: ResolveReportDto,
  ) {
    const adminId = req.user?.id || 'admin-id';
    const userRole = req.user?.role || 'admin';
    return this.moderationService.resolveReport(adminId, userRole, id, dto);
  }
}
