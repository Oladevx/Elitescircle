import { IsUUID, IsObject, IsNotEmpty } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class AutosaveAnswersDto {
  @ApiProperty({ description: 'Quiz Attempt UUID' })
  @IsUUID()
  attemptId: string;

  @ApiProperty({
    description: 'Map of question_id to selected_option_index',
    example: { q1: 1, q2: 0 },
  })
  @IsObject()
  @IsNotEmpty()
  answers: Record<string, number>;
}
