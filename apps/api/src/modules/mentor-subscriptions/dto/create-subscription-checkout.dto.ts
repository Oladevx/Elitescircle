import { IsString, IsIn, IsOptional, IsNotEmpty } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class CreateSubscriptionCheckoutDto {
  @ApiProperty({ description: 'Mentor subscription tier', enum: ['premium', 'pro'] })
  @IsIn(['premium', 'pro'])
  tier: 'premium' | 'pro';

  @ApiProperty({ description: 'Billing interval', enum: ['monthly', 'annual'] })
  @IsIn(['monthly', 'annual'])
  interval: 'monthly' | 'annual';

  @ApiProperty({ description: 'Unique client idempotency key' })
  @IsString()
  @IsNotEmpty()
  idempotencyKey: string;

  @ApiProperty({ description: 'Explicit provider override', required: false, enum: ['paystack', 'flutterwave', 'stripe'] })
  @IsString()
  @IsOptional()
  providerOverride?: 'paystack' | 'flutterwave' | 'stripe';
}
