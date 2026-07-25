import {
  Body,
  Controller,
  Get,
  Param,
  Post,
  Request,
} from '@nestjs/common';
import { LiveSessionsService } from './live-sessions.service';
import { CreateLiveSessionDto } from './dto/create-live-session.dto';
import { SetOverrideUrlDto } from './dto/set-override-url.dto';

@Controller('live-sessions')
export class LiveSessionsController {
  constructor(private readonly liveSessionsService: LiveSessionsService) {}

  @Post()
  async createSession(
    @Request() req: any,
    @Body() dto: CreateLiveSessionDto,
  ) {
    const hostId = req.user?.id || 'mentor-id';
    const hostRole = req.user?.role || 'mentor';
    return this.liveSessionsService.createSession(hostId, hostRole, dto);
  }

  @Get(':id/join')
  async joinSession(@Param('id') id: string, @Request() req: any) {
    const userId = req.user?.id || 'demo-user-id';
    const userRole = req.user?.role || 'student';
    return this.liveSessionsService.joinSession(userId, userRole, id);
  }

  @Post(':id/override')
  async setOverrideUrl(
    @Param('id') id: string,
    @Request() req: any,
    @Body() dto: SetOverrideUrlDto,
  ) {
    const hostId = req.user?.id || 'mentor-id';
    const hostRole = req.user?.role || 'mentor';
    return this.liveSessionsService.setOverrideUrl(hostId, hostRole, id, dto);
  }

  @Post(':id/end')
  async endSession(@Param('id') id: string, @Request() req: any) {
    const hostId = req.user?.id || 'mentor-id';
    const hostRole = req.user?.role || 'mentor';
    return this.liveSessionsService.endSession(hostId, hostRole, id);
  }
}
