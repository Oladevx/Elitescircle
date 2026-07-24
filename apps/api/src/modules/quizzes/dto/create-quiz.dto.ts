import {
  IsUUID,
  IsString,
  IsNotEmpty,
  IsArray,
  ValidateNested,
  IsInt,
  Min,
  Max,
  IsOptional,
  ArrayMinSize,
} from 'class-validator';
import { Type } from 'class-transformer';
import { ApiProperty } from '@nestjs/swagger';

export class QuizQuestionDto {
  @ApiProperty({ description: 'Question ID', example: 'q1' })
  @IsString()
  @IsNotEmpty()
  id: string;

  @ApiProperty({ description: 'Question text / prompt' })
  @IsString()
  @IsNotEmpty()
  prompt: string;

  @ApiProperty({ description: 'Multiple choice options', example: ['Option A', 'Option B', 'Option C', 'Option D'] })
  @IsArray()
  @ArrayMinSize(2)
  @IsString({ each: true })
  options: string[];

  @ApiProperty({ description: 'Zero-based index of correct option', example: 1 })
  @IsInt()
  @Min(0)
  correctOptionIndex: number;

  @ApiProperty({ description: 'Explanation for correct answer', required: false })
  @IsString()
  @IsOptional()
  explanation?: string;
}

export class CreateQuizDto {
  @ApiProperty({ description: 'Parent Lesson UUID' })
  @IsUUID()
  lessonId: string;

  @ApiProperty({ description: 'Quiz Title' })
  @IsString()
  @IsNotEmpty()
  title: string;

  @ApiProperty({ description: 'List of multiple choice questions', type: [QuizQuestionDto] })
  @IsArray()
  @ArrayMinSize(1)
  @ValidateNested({ each: true })
  @Type(() => QuizQuestionDto)
  questions: QuizQuestionDto[];

  @ApiProperty({ description: 'Passing percentage threshold', default: 70 })
  @IsInt()
  @Min(1)
  @Max(100)
  @IsOptional()
  passPercentage?: number;

  @ApiProperty({ description: 'Maximum allowed attempts (0 = unlimited)', default: 0 })
  @IsInt()
  @Min(0)
  @IsOptional()
  maxAttempts?: number;
}
