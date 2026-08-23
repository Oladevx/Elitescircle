import {
  Body,
  Controller,
  Get,
  Param,
  Post,
  Request,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth } from '@nestjs/swagger';
import { LiveSessionsService } from './live-sessions.service';
import { CreateLiveSessionDto } from './dto/create-live-session.dto';
import { SetOverrideUrlDto } from './dto/set-override-url.dto';
import { SupabaseJwtGuard } from '../auth/guards/supabase-jwt.guard';

@Controller('live-sessions')
@UseGuards(SupabaseJwtGuard)
@ApiBearerAuth()
export class LiveSessionsController {
  constructor(private readonly liveSessionsService: LiveSessionsService) {}

  @Post()
  async createSession(
    @Request() req: any,
    @Body() dto: CreateLiveSessionDto,
  ) {
    const hostId = req.user.sub as string;
    const hostRole = (req.user.user_metadata?.role_primary as string) ?? 'student';
    return this.liveSessionsService.createSession(hostId, hostRole, dto);
  }

  @Get(':id/join')
  async joinSession(@Param('id') id: string, @Request() req: any) {
    const userId = req.user.sub as string;
    const userRole = (req.user.user_metadata?.role_primary as string) ?? 'student';
    return this.liveSessionsService.joinSession(userId, userRole, id);
  }

  @Post(':id/livekit-token')
  async getLiveKitToken(@Param('id') id: string, @Request() req: any) {
    const userId = req.user.sub as string;
    const userRole = (req.user.user_metadata?.role_primary as string) ?? 'student';
    const userName = (req.user.user_metadata?.display_name as string) ??
      (req.user.user_metadata?.full_name as string) ??
      'Participant';
    return this.liveSessionsService.getLiveKitToken(userId, userName, userRole, id);
  }

  @Post(':id/override')
  async setOverrideUrl(
    @Param('id') id: string,
    @Request() req: any,
    @Body() dto: SetOverrideUrlDto,
  ) {
    const hostId = req.user.sub as string;
    const hostRole = (req.user.user_metadata?.role_primary as string) ?? 'student';
    return this.liveSessionsService.setOverrideUrl(hostId, hostRole, id, dto);
  }

  @Post(':id/end')
  async endSession(@Param('id') id: string, @Request() req: any) {
    const hostId = req.user.sub as string;
    const hostRole = (req.user.user_metadata?.role_primary as string) ?? 'student';
    return this.liveSessionsService.endSession(hostId, hostRole, id);
  }
}
