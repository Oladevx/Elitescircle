import { IsString, IsNotEmpty } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class VerifyCertificateDto {
  @ApiProperty({ description: 'Unique certificate verification code', example: 'KM-2026-8F92A1' })
  @IsString()
  @IsNotEmpty()
  verifyCode: string;
}
