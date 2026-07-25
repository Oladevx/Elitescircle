import { IsBoolean, IsNotEmpty, IsOptional, IsString } from 'class-validator';

export class CreatePrayerRequestDto {
  @IsString()
  @IsNotEmpty()
  title: string;

  @IsString()
  @IsNotEmpty()
  body: string;

  @IsBoolean()
  @IsOptional()
  isAnonymous?: boolean;
}
