import { IsUUID, IsInt, Min } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class UpdateVideoProgressDto {
  @ApiProperty({ description: 'Lesson UUID' })
  @IsUUID()
  lessonId: string;

  @ApiProperty({ description: 'Watched duration in seconds' })
  @IsInt()
  @Min(0)
  watchSeconds: number;

  @ApiProperty({ description: 'Total media duration in seconds' })
  @IsInt()
  @Min(1)
  durationSeconds: number;
}
