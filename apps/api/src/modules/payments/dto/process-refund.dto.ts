import { IsUUID, IsString, IsNotEmpty, IsInt, Min, IsOptional, IsBoolean } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class ProcessRefundDto {
  @ApiProperty({ description: 'Payment UUID to refund' })
  @IsUUID()
  paymentId: string;

  @ApiProperty({ description: 'Refund amount in cents (optional, defaults to full payment amount)', required: false })
  @IsInt()
  @Min(1)
  @IsOptional()
  amountCents?: number;

  @ApiProperty({ description: 'Mandatory reason for issuing refund' })
  @IsString()
  @IsNotEmpty()
  reason: string;

  @ApiProperty({ description: 'Admin override flag to bypass 14-day policy window', default: false, required: false })
  @IsBoolean()
  @IsOptional()
  forceOverride?: boolean;
}
