import { IsOptional, IsUUID } from 'class-validator';

export class GetAnalyticsDto {
  @IsUUID()
  @IsOptional()
  programId?: string;
}
