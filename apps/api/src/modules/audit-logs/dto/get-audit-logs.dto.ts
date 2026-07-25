import { IsOptional, IsString } from 'class-validator';

export class GetAuditLogsDto {
  @IsString()
  @IsOptional()
  action?: string;

  @IsString()
  @IsOptional()
  targetType?: string;

  @IsString()
  @IsOptional()
  actorId?: string;
}
