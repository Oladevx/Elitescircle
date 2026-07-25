import { IsInt, IsNotEmpty, IsString, Min } from 'class-validator';

export class ProcessRecordingDto {
  @IsString()
  @IsNotEmpty()
  r2Key: string;

  @IsInt()
  @Min(1)
  durationSeconds: number;
}
