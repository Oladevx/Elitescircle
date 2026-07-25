import { IsUUID, IsString, IsNotEmpty, IsInt, Min, IsOptional } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class CreatePaymentIntentDto {
  @ApiProperty({ description: 'Program UUID' })
  @IsUUID()
  programId: string;

  @ApiProperty({ description: 'Enrollment UUID (optional)', required: false })
  @IsUUID()
  @IsOptional()
  enrollmentId?: string;

  @ApiProperty({ description: 'Unique Client Idempotency Key' })
  @IsString()
  @IsNotEmpty()
  idempotencyKey: string;

  @ApiProperty({ description: 'Explicit provider override', required: false, enum: ['paystack', 'flutterwave', 'stripe'] })
  @IsString()
  @IsOptional()
  providerOverride?: 'paystack' | 'flutterwave' | 'stripe';
}
