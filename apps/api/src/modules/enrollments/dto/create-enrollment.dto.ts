import { IsUUID, IsOptional, IsBoolean } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class CreateEnrollmentDto {
  @ApiProperty({ description: 'Program UUID' })
  @IsUUID()
  programId: string;

  @ApiProperty({ description: 'Cohort Schedule UUID (optional)', required: false })
  @IsUUID()
  @IsOptional()
  cohortId?: string;

  @ApiProperty({ description: 'Is free program flag (ignored server-side; derived from program price)', required: false, default: false })
  @IsBoolean()
  @IsOptional()
  isFree?: boolean;
}
