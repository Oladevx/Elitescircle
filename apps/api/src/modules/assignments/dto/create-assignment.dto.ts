import {
  IsUUID,
  IsString,
  IsNotEmpty,
  IsIn,
  IsInt,
  Min,
  IsOptional,
  IsDateString,
} from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class CreateAssignmentDto {
  @ApiProperty({ description: 'Parent Lesson UUID' })
  @IsUUID()
  lessonId: string;

  @ApiProperty({ description: 'Assignment Prompt / Question Instructions' })
  @IsString()
  @IsNotEmpty()
  prompt: string;

  @ApiProperty({ description: 'Submission format allowed', enum: ['text', 'file', 'both'], default: 'text' })
  @IsIn(['text', 'file', 'both'])
  @IsOptional()
  submissionType?: 'text' | 'file' | 'both';

  @ApiProperty({ description: 'Maximum score possible', default: 100 })
  @IsInt()
  @Min(1)
  @IsOptional()
  maxScore?: number;

  @ApiProperty({ description: 'Optional due date ISO timestamp', required: false })
  @IsDateString()
  @IsOptional()
  dueAt?: string;
}
