import {
  Controller,
  Post,
  Get,
  Body,
  Param,
  UseGuards,
  Req,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { MediaStorageService } from './media-storage.service';
import { RequestPresignedUploadDto } from './dto/request-presigned-url.dto';
import { ConfirmUploadDto } from './dto/confirm-upload.dto';
import { SupabaseJwtGuard } from '../auth/guards/supabase-jwt.guard';

@ApiTags('media')
@Controller('media')
@UseGuards(SupabaseJwtGuard)
@ApiBearerAuth()
export class MediaController {
  constructor(private readonly mediaStorageService: MediaStorageService) {}

  @Post('presigned-upload')
  @ApiOperation({ summary: 'Generate direct-to-R2 presigned upload URL with MIME/size validation' })
  async requestPresignedUpload(@Req() req: any, @Body() dto: RequestPresignedUploadDto) {
    return this.mediaStorageService.generatePresignedUploadUrl(req.user.sub, dto);
  }

  @Post('confirm-upload')
  @ApiOperation({ summary: 'Notify backend on R2 upload completion to finalize asset status' })
  async confirmUpload(@Req() req: any, @Body() dto: ConfirmUploadDto) {
    return this.mediaStorageService.confirmUpload(req.user.sub, dto);
  }

  @Get(':assetId/signed-url')
  @ApiOperation({ summary: 'Generate short-lived signed playback/download URL for authorized users' })
  async getSignedReadUrl(@Req() req: any, @Param('assetId') assetId: string) {
    return this.mediaStorageService.generateSignedReadUrl(req.user.sub, assetId);
  }
}
