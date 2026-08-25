import {
  BadRequestException,
  Body,
  Controller,
  Get,
  Post,
  Query,
  Request,
  UseGuards,
} from '@nestjs/common';
import { ApiTags, ApiBearerAuth } from '@nestjs/swagger';
import { AuditLogsService } from './audit-logs.service';
import { GetAuditLogsDto } from './dto/get-audit-logs.dto';
import { SupabaseJwtGuard } from '../auth/guards/supabase-jwt.guard';
import { RolesGuard } from '../../shared/guards/roles.guard';
import { Roles } from '../../shared/decorators/roles.decorator';
import { extractUserRole } from '../../shared/auth/get-user-role';

@ApiTags('audit-logs')
@ApiBearerAuth()
@UseGuards(SupabaseJwtGuard, RolesGuard)
@Roles('admin')
@Controller('audit-logs')
export class AuditLogsController {
  constructor(private readonly auditLogsService: AuditLogsService) {}

  @Get()
  async getAuditLogs(
    @Request() req: any,
    @Query() dto: GetAuditLogsDto,
  ) {
    const userId = req.user!.id;
    const userRole = extractUserRole(req.user);
    return this.auditLogsService.getAuditLogs(userId, userRole, dto);
  }

  @Post('test-entry')
  async createTestAuditEntry(@Body() body: any) {
    if (!body.actorId) {
      throw new BadRequestException('actorId is required to create an audit entry.');
    }
    return this.auditLogsService.logAction(
      body.actorId,
      body.actorRole || 'admin',
      body.action || 'TEST_SENSITIVE_ACTION',
      body.targetType || 'system',
      body.targetId || 'sys-1',
      body.metadata || { test: true },
    );
  }
}
