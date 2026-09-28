import { IsNotEmpty, IsOptional, IsString, IsUUID } from 'class-validator';

export class PurchaseTicketDto {
  @IsUUID()
  @IsNotEmpty()
  tierId: string;

  @IsString()
  @IsOptional()
  paymentId?: string;

  @IsString()
  @IsOptional()
  paymentReference?: string;
}
