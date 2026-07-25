import { IsString, IsNotEmpty, MaxLength, IsOptional } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class RejectVerificationDto {
  @ApiProperty({ description: 'Mandatory reason for rejecting mentor verification' })
  @IsString()
  @IsNotEmpty()
  @MaxLength(500)
  reason: string;
}

export class SuspendUserDto {
  @ApiProperty({ description: 'Optional administrative note for user suspension', required: false })
  @IsString()
  @IsOptional()
  @MaxLength(500)
  note?: string;
}
