import { IsNotEmpty, IsString } from 'class-validator';

export class ReportFailureDto {
  @IsString()
  @IsNotEmpty()
  reason: string;
}
