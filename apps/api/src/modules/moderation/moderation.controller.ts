import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  Patch,
  Post,
  Request,
  UnauthorizedException,
  UseGuards,
} from '@nestjs/common';
import { ApiTags, ApiBearerAuth } from '@nestjs/swagger';
import { ModerationService } from './moderation.service';
import { CreateReportDto } from './dto/create-report.dto';
import { ResolveReportDto } from './dto/resolve-report.dto';
import { SupabaseJwtGuard } from '../auth/guards/supabase-jwt.guard';
import { RolesGuard } from '../../shared/guards/roles.guard';
import { Roles } from '../../shared/decorators/roles.decorator';
import { extractUserRole } from '../../shared/auth/get-user-role';

@ApiTags('moderation')
@ApiBearerAuth()
@UseGuards(SupabaseJwtGuard)
@Controller()
export class ModerationController {
  constructor(private readonly moderationService: ModerationService) {}

  @Post('moderation/reports')
  async createReport(@Request() req: any, @Body() dto: CreateReportDto) {
    const userId = req.user!.id;
    return this.moderationService.createReport(userId, dto);
  }

  @Post('moderation/posts/:id/pin')
  @UseGuards(RolesGuard)
  @Roles('mentor', 'admin')
  async pinPost(@Param('id') id: string, @Request() req: any) {
    const userId = req.user!.id;
    return this.moderationService.moderatePost(userId, extractUserRole(req.user), id, 'pin');
  }

  @Post('moderation/posts/:id/unpin')
  @UseGuards(RolesGuard)
  @Roles('mentor', 'admin')
  async unpinPost(@Param('id') id: string, @Request() req: any) {
    const userId = req.user!.id;
    return this.moderationService.moderatePost(userId, extractUserRole(req.user), id, 'unpin');
  }

  @Delete('moderation/posts/:id')
  @UseGuards(RolesGuard)
  @Roles('mentor', 'admin')
  async deletePost(@Param('id') id: string, @Request() req: any) {
    const userId = req.user!.id;
    return this.moderationService.moderatePost(userId, extractUserRole(req.user), id, 'delete');
  }

  @Get('admin/reports')
  @UseGuards(RolesGuard)
  @Roles('admin')
  async getAdminReportQueue(@Request() req: any) {
    return this.moderationService.getAdminReportQueue(extractUserRole(req.user));
  }

  @Patch('admin/reports/:id/resolve')
  @UseGuards(RolesGuard)
  @Roles('admin')
  async resolveReport(
    @Param('id') id: string,
    @Request() req: any,
    @Body() dto: ResolveReportDto,
  ) {
    const adminId = req.user?.id;
    if (!adminId) {
      throw new UnauthorizedException('Authenticated user required.');
    }
    return this.moderationService.resolveReport(adminId, extractUserRole(req.user), id, dto);
  }
}
