import { IsNotEmpty, IsOptional, IsString, IsUrl, IsUUID } from 'class-validator';

export class CreateLiveSessionDto {
  @IsString()
  @IsNotEmpty()
  title: string;

  @IsUUID()
  @IsOptional()
  mentorshipId?: string;

  @IsUUID()
  @IsOptional()
  bookingId?: string;

  @IsString()
  @IsOptional()
  scheduledAt?: string;

  @IsUrl()
  @IsOptional()
  overrideUrl?: string;
}
