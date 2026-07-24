import {
  IsUUID,
  IsString,
  IsNotEmpty,
  IsIn,
  IsOptional,
  IsInt,
  Min,
  IsDateString,
} from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class CreateLessonDto {
  @ApiProperty({ description: 'Parent Module UUID' })
  @IsUUID()
  moduleId: string;

  @ApiProperty({ description: 'Lesson Title' })
  @IsString()
  @IsNotEmpty()
  title: string;

  @ApiProperty({ description: 'Lesson Description / Summary', required: false })
  @IsString()
  @IsOptional()
  description?: string;

  @ApiProperty({ description: 'Content type', enum: ['video', 'audio', 'pdf', 'slides', 'quiz', 'assignment'] })
  @IsIn(['video', 'audio', 'pdf', 'slides', 'quiz', 'assignment'])
  contentType: 'video' | 'audio' | 'pdf' | 'slides' | 'quiz' | 'assignment';

  @ApiProperty({ description: 'Optional Drip release ISO timestamp', required: false })
  @IsDateString()
  @IsOptional()
  dripAvailableAt?: string;

  @ApiProperty({ description: 'Duration in seconds', required: false, default: 0 })
  @IsInt()
  @Min(0)
  @IsOptional()
  durationSeconds?: number;
}

export class UpdateLessonDto {
  @ApiProperty({ description: 'Lesson Title', required: false })
  @IsString()
  @IsOptional()
  title?: string;

  @ApiProperty({ description: 'Lesson Description', required: false })
  @IsString()
  @IsOptional()
  description?: string;

  @ApiProperty({ description: 'Content type', required: false })
  @IsIn(['video', 'audio', 'pdf', 'slides', 'quiz', 'assignment'])
  @IsOptional()
  contentType?: 'video' | 'audio' | 'pdf' | 'slides' | 'quiz' | 'assignment';

  @ApiProperty({ description: 'Drip release ISO timestamp', required: false })
  @IsDateString()
  @IsOptional()
  dripAvailableAt?: string;

  @ApiProperty({ description: 'Duration in seconds', required: false })
  @IsInt()
  @Min(0)
  @IsOptional()
  durationSeconds?: number;
}
