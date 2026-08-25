import { Controller, Get, UseGuards } from '@nestjs/common';
import { ApiTags, ApiBearerAuth } from '@nestjs/swagger';
import { SecurityService } from './security.service';
import { SupabaseJwtGuard } from '../auth/guards/supabase-jwt.guard';
import { RolesGuard } from '../../shared/guards/roles.guard';
import { Roles } from '../../shared/decorators/roles.decorator';

@ApiTags('security')
@Controller('security')
export class SecurityController {
  constructor(private readonly securityService: SecurityService) {}

  @Get('health')
  async getSecurityHealth() {
    return this.securityService.getSecurityHealth();
  }

  @Get('events')
  @ApiBearerAuth()
  @UseGuards(SupabaseJwtGuard, RolesGuard)
  @Roles('admin')
  async getSecurityEvents() {
    return this.securityService.getSecurityEvents();
  }
}
