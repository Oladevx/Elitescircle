import {
  IsString,
  IsNotEmpty,
  IsIn,
  IsInt,
  Min,
  IsOptional,
  IsUUID,
  IsDateString,
} from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class CreateCouponDto {
  @ApiProperty({ description: 'Coupon Promo Code (e.g. SUMMER20)' })
  @IsString()
  @IsNotEmpty()
  code: string;

  @ApiProperty({ description: 'Discount Type: percentage or fixed_cents', enum: ['percentage', 'fixed_cents'] })
  @IsIn(['percentage', 'fixed_cents'])
  discountType: 'percentage' | 'fixed_cents';

  @ApiProperty({ description: 'Discount Value (e.g. 20 for 20%, or 1500 for $15 off)' })
  @IsInt()
  @Min(1)
  discountValue: number;

  @ApiProperty({ description: 'Program UUID (optional for catalog-wide discount)', required: false })
  @IsUUID()
  @IsOptional()
  programId?: string;

  @ApiProperty({ description: 'Expiration date ISO string', required: false })
  @IsDateString()
  @IsOptional()
  expiresAt?: string;

  @ApiProperty({ description: 'Maximum allowed redemption count', required: false })
  @IsInt()
  @Min(1)
  @IsOptional()
  maxRedemptions?: number;
}
