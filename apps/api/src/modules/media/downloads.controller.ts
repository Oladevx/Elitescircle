import {
  Controller,
  Get,
  Param,
  Req,
  UseGuards,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { DownloadsService } from './downloads.service';
import { SupabaseJwtGuard } from '../auth/guards/supabase-jwt.guard';
import { extractUserRole } from '../../shared/auth/get-user-role';

@ApiTags('downloads')
@ApiBearerAuth()
@UseGuards(SupabaseJwtGuard)
@Controller('downloads')
export class DownloadsController {
  constructor(private readonly downloadsService: DownloadsService) {}

  @Get('digital-products/:productId')
  @ApiOperation({ summary: 'Signed download URL for a purchased digital product' })
  async getProductDownloadUrl(@Req() req: any, @Param('productId') productId: string) {
    return this.downloadsService.getDigitalProductDownloadUrl(req.user.sub, productId);
  }

  @Get('live-sessions/:sessionId/recording')
  @ApiOperation({ summary: 'Signed playback URL for an available session recording' })
  async getSessionRecordingUrl(@Req() req: any, @Param('sessionId') sessionId: string) {
    return this.downloadsService.getSessionRecordingUrl(
      req.user.sub,
      extractUserRole(req.user),
      sessionId,
    );
  }
}
