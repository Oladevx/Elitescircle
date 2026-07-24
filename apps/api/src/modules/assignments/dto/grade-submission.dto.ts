import {
  IsUUID,
  IsInt,
  Min,
  IsString,
  IsNotEmpty,
  IsIn,
  IsOptional,
} from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class GradeSubmissionDto {
  @ApiProperty({ description: 'Submission UUID' })
  @IsUUID()
  submissionId: string;

  @ApiProperty({ description: 'Score assigned by mentor' })
  @IsInt()
  @Min(0)
  score: number;

  @ApiProperty({ description: 'Constructive written feedback' })
  @IsString()
  @IsNotEmpty()
  feedback: string;

  @ApiProperty({ description: 'Status outcome', enum: ['graded', 'resubmission_requested'], default: 'graded' })
  @IsIn(['graded', 'resubmission_requested'])
  @IsOptional()
  status?: 'graded' | 'resubmission_requested';
}
