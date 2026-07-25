import { IsBoolean, IsOptional } from 'class-validator';

export class StartRecordingDto {
  @IsBoolean()
  @IsOptional()
  optIn?: boolean = true;
}
