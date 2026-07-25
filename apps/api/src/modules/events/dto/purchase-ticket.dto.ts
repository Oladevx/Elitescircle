import { IsNotEmpty, IsUUID } from 'class-validator';

export class PurchaseTicketDto {
  @IsUUID()
  @IsNotEmpty()
  tierId: string;
}
