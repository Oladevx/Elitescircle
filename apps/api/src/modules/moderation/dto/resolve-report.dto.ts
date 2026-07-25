import { IsEnum, IsNotEmpty, IsOptional, IsString } from 'class-validator';

export enum ReportResolutionStatus {
  RESOLVED = 'resolved',
  DISMISSED = 'dismissed',
}

export class ResolveReportDto {
  @IsEnum(ReportResolutionStatus)
  @IsNotEmpty()
  status: ReportResolutionStatus;

  @IsString()
  @IsOptional()
  notes?: string;

  @IsOptional()
  deleteTargetContent?: boolean;
}
