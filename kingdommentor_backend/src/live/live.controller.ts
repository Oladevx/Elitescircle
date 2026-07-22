import { Controller, Get, Query, BadRequestException } from '@nestjs/common';
import { LiveService } from './live.service';

@Controller('api/v1/live')
export class LiveController {
  constructor(private readonly liveService: LiveService) {}

  @Get('recording-url')
  async getRecordingUrl(@Query('sessionId') sessionId: string) {
    if (!sessionId) {
      throw new BadRequestException('sessionId query param is required');
    }
    return this.liveService.getRecordingUrl(sessionId);
  }
}
