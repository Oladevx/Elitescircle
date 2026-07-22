import { Controller, Post, Body, UseGuards, BadRequestException } from '@nestjs/common';
import { StorageService } from './storage.service';

export class PresignedUrlDto {
  userId: string;
  fileCategory: 'id_document' | 'recommendation_letter';
  fileName: string;
  contentType: string;
}

@Controller('api/v1/storage')
export class StorageController {
  constructor(private readonly storageService: StorageService) {}

  @Post('presigned-upload-url')
  async getPresignedUploadUrl(@Body() body: PresignedUrlDto) {
    if (!body.userId || !body.fileName || !body.fileCategory || !body.contentType) {
      throw new BadRequestException('userId, fileCategory, fileName, and contentType are required');
    }

    return this.storageService.getPresignedUploadUrl(
      body.userId,
      body.fileCategory,
      body.fileName,
      body.contentType,
    );
  }
}
