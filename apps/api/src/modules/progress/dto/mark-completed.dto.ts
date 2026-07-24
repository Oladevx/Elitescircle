import { IsUUID } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class MarkLessonCompletedDto {
  @ApiProperty({ description: 'Lesson UUID to mark as completed (e.g. PDF/slides read)' })
  @IsUUID()
  lessonId: string;
}
