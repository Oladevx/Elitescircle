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
import { SessionRecordingService } from './session-recording.service';
import { StartRecordingDto } from './dto/start-recording.dto';
import { ProcessRecordingDto } from './dto/process-recording.dto';
import { ReportFailureDto } from './dto/report-failure.dto';
import { SupabaseJwtGuard } from '../auth/guards/supabase-jwt.guard';

@Controller('live-sessions')
@UseGuards(SupabaseJwtGuard)
@ApiBearerAuth()
export class SessionRecordingController {
  constructor(private readonly sessionRecordingService: SessionRecordingService) {}

  @Post(':id/recording/start')
  async startRecording(
    @Param('id') id: string,
    @Request() req: any,
    @Body() dto: StartRecordingDto,
  ) {
    const hostId = req.user.sub as string;
    const hostRole = (req.user.user_metadata?.role_primary as string) ?? 'student';
    return this.sessionRecordingService.startRecording(hostId, hostRole, id, dto);
  }

  @Post(':id/recording/process')
  async processRecording(
    @Param('id') id: string,
    @Body() dto: ProcessRecordingDto,
  ) {
    return this.sessionRecordingService.processRecording(id, dto);
  }

  @Get(':id/recording-url')
  async getSignedRecordingUrl(@Param('id') id: string, @Request() req: any) {
    const userId = req.user.sub as string;
    const userRole = (req.user.user_metadata?.role_primary as string) ?? 'student';
    return this.sessionRecordingService.getSignedRecordingUrl(userId, userRole, id);
  }

  @Post(':id/recording/fail')
  async reportFailure(
    @Param('id') id: string,
    @Request() req: any,
    @Body() dto: ReportFailureDto,
  ) {
    const hostId = req.user.sub as string;
    const hostRole = (req.user.user_metadata?.role_primary as string) ?? 'student';
    return this.sessionRecordingService.reportFailure(hostId, hostRole, id, dto);
  }
}
