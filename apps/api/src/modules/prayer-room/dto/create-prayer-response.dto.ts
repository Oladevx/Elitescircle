import { IsNotEmpty, IsString, IsUUID } from 'class-validator';

export class CreatePrayerResponseDto {
  @IsUUID()
  @IsNotEmpty()
  requestId: string;

  @IsString()
  @IsNotEmpty()
  body: string;
}
