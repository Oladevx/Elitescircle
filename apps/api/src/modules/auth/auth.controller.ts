import {
  Controller,
  Post,
  Get,
  Body,
  UseGuards,
  Req,
  Headers,
  UnauthorizedException,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { ConfigService } from '@nestjs/config';
import { ThrottlerGuard, Throttle } from '@nestjs/throttler';
import { AuthService } from './auth.service';
import { SyncUserDto, RoleUpgradeRequestDto } from './dto/sync-user.dto';
import { SupabaseJwtGuard } from './guards/supabase-jwt.guard';

@ApiTags('auth')
@Controller('auth')
@UseGuards(ThrottlerGuard)
export class AuthController {
  constructor(
    private readonly authService: AuthService,
    private readonly configService: ConfigService,
  ) {}

  @Post('sync')
  @ApiOperation({ summary: 'Webhook endpoint for Supabase Auth event sync' })
  @Throttle({ short: { ttl: 60000, limit: 30 } })
  async syncUser(
    @Body() dto: SyncUserDto,
    @Headers('x-webhook-secret') webhookSecret: string,
  ) {
    const expectedSecret = this.configService.get<string>(
      'SUPABASE_WEBHOOK_SECRET',
      '',
    );

    if (!expectedSecret || webhookSecret !== expectedSecret) {
      throw new UnauthorizedException('Invalid webhook secret header');
    }

    return this.authService.syncUser(dto);
  }

  @Get('me')
  @UseGuards(SupabaseJwtGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get current user profile and role' })
  async getMe(@Req() req: any) {
    const userId = req.user.sub;
    return this.authService.getCurrentUser(userId);
  }

  @Post('role-upgrade-request')
  @UseGuards(SupabaseJwtGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Apply for mentor role upgrade' })
  async requestMentorUpgrade(
    @Req() req: any,
    @Body() dto: RoleUpgradeRequestDto,
  ) {
    const userId = req.user.sub;
    return this.authService.requestMentorUpgrade(userId, dto);
  }
}
