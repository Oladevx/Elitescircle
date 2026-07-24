import { IsUUID, IsObject, IsOptional } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class SubmitQuizAttemptDto {
  @ApiProperty({ description: 'Quiz Attempt UUID' })
  @IsUUID()
  attemptId: string;

  @ApiProperty({
    description: 'Final map of question_id to selected_option_index',
    example: { q1: 1, q2: 0 },
    required: false,
  })
  @IsObject()
  @IsOptional()
  answers?: Record<string, number>;
}
