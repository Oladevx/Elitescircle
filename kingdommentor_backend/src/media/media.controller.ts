import { Controller, Get, Query, BadRequestException } from '@nestjs/common';
import { MediaService } from './media.service';

@Controller('api/v1/media')
export class MediaController {
  constructor(private readonly mediaService: MediaService) {}

  @Get('playback-url')
  async getPlaybackUrl(@Query('userId') userId: string, @Query('lessonId') lessonId: string) {
    if (!userId || !lessonId) {
      throw new BadRequestException('userId and lessonId query params are required');
    }
    return this.mediaService.getPresignedPlaybackUrl(userId, lessonId);
  }
}
