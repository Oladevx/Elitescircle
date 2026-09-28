import {
  Controller,
  Get,
  Post,
  Body,
  Param,
  Query,
  UseGuards,
  Req,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { AdminService } from './admin.service';
import { RejectVerificationDto, SuspendUserDto } from './dto/admin-action.dto';
import { TriggerPayoutDto } from './dto/trigger-payout.dto';
import { SupabaseJwtGuard } from '../auth/guards/supabase-jwt.guard';
import { RolesGuard } from './guards/roles.guard';
import { Roles } from './decorators/roles.decorator';

@ApiTags('admin')
@Controller('admin')
@UseGuards(SupabaseJwtGuard, RolesGuard)
@Roles('admin')
@ApiBearerAuth()
export class AdminController {
  constructor(private readonly adminService: AdminService) {}

  @Get('verifications')
  @ApiOperation({ summary: 'Get pending mentor verification queue' })
  async getPendingVerifications(@Query('page') page?: string, @Query('limit') limit?: string) {
    return this.adminService.getPendingVerifications({ page: Number(page), limit: Number(limit) });
  }

  @Post('verifications/:id/approve')
  @ApiOperation({ summary: 'Approve mentor verification submission' })
  async approveVerification(@Req() req: any, @Param('id') mentorId: string) {
    return this.adminService.approveVerification(req.user.sub, mentorId);
  }

  @Post('verifications/:id/reject')
  @ApiOperation({ summary: 'Reject mentor verification submission with reason' })
  async rejectVerification(
    @Req() req: any,
    @Param('id') mentorId: string,
    @Body() dto: RejectVerificationDto,
  ) {
    return this.adminService.rejectVerification(req.user.sub, mentorId, dto);
  }

  @Get('users')
  @ApiOperation({ summary: 'Search and list platform users' })
  async getUsers(@Query('search') search?: string, @Query('page') page?: string, @Query('limit') limit?: string) {
    return this.adminService.getUsers(search, { page: Number(page), limit: Number(limit) });
  }

  @Post('users/:id/suspend')
  @ApiOperation({ summary: 'Suspend user account' })
  async suspendUser(
    @Req() req: any,
    @Param('id') userId: string,
    @Body() dto: SuspendUserDto,
  ) {
    return this.adminService.suspendUser(req.user.sub, userId, dto);
  }

  @Post('users/:id/reinstate')
  @ApiOperation({ summary: 'Reinstate suspended user account' })
  async reinstateUser(@Req() req: any, @Param('id') userId: string) {
    return this.adminService.reinstateUser(req.user.sub, userId);
  }

  // ── Payout Endpoints (Loop 15) ──────────────────────────────────────────

  @Get('payouts/balances')
  @ApiOperation({ summary: 'List mentor payable balances, gross revenue, and platform fee breakdown' })
  async getMentorPayableBalances() {
    return this.adminService.getMentorPayableBalances();
  }

  @Post('payouts/trigger')
  @ApiOperation({ summary: 'Manually trigger payout for a mentor' })
  async triggerMentorPayout(@Req() req: any, @Body() dto: TriggerPayoutDto) {
    return this.adminService.triggerMentorPayout(req.user.sub, dto);
  }
}
