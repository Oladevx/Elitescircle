import { IsNotEmpty, IsOptional, IsString, IsUUID } from 'class-validator';

export class PurchaseProductDto {
  @IsUUID()
  @IsNotEmpty()
  productId: string;

  @IsString()
  @IsOptional()
  paymentMethodId?: string;

  @IsString()
  @IsOptional()
  paymentId?: string;

  @IsString()
  @IsOptional()
  paymentReference?: string;
}
