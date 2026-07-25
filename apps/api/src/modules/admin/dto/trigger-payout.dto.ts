import { IsUUID, IsInt, Min, IsString, IsNotEmpty, IsOptional } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class TriggerPayoutDto {
  @ApiProperty({ description: 'Mentor User UUID' })
  @IsUUID()
  mentorId: string;

  @ApiProperty({ description: 'Payout amount in cents' })
  @IsInt()
  @Min(1)
  amountCents: number;

  @ApiProperty({ description: 'Currency code', default: 'USD' })
  @IsString()
  @IsOptional()
  currency?: string;

  @ApiProperty({ description: 'Payout method (bank_transfer, paystack_transfer, stripe_connect, manual)', default: 'manual' })
  @IsString()
  @IsOptional()
  payoutMethod?: string;

  @ApiProperty({ description: 'Bank / Transfer Reference ID', required: false })
  @IsString()
  @IsOptional()
  referenceId?: string;

  @ApiProperty({ description: 'Admin Notes', required: false })
  @IsString()
  @IsOptional()
  notes?: string;
}
