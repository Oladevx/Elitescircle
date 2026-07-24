import {
  IsString,
  IsNotEmpty,
  IsIn,
  IsInt,
  Min,
  Max,
  IsUUID,
  IsOptional,
} from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class RequestPresignedUploadDto {
  @ApiProperty({ description: 'Original file name', example: 'mentorship_session_1.mp4' })
  @IsString()
  @IsNotEmpty()
  fileName: string;

  @ApiProperty({
    description: 'MIME type of media file',
    example: 'video/mp4',
  })
  @IsString()
  @IsIn([
    'video/mp4',
    'video/webm',
    'video/quicktime',
    'audio/mpeg',
    'audio/wav',
    'audio/mp4',
    'application/pdf',
    'application/vnd.ms-powerpoint',
    'application/vnd.openxmlformats-officedocument.presentationml.presentation',
  ])
  mimeType: string;

  @ApiProperty({
    description: 'File size in bytes (Max 2GB)',
    example: 157286400,
  })
  @IsInt()
  @Min(1024) // Min 1KB
  @Max(2147483648) // Max 2GB
  sizeBytes: number;

  @ApiProperty({ description: 'Optional Lesson UUID to attach file to', required: false })
  @IsUUID()
  @IsOptional()
  lessonId?: string;
}
