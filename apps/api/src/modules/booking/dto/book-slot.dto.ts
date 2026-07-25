import { IsDateString, IsNotEmpty, IsUUID } from 'class-validator';

export class BookSlotDto {
  @IsUUID()
  @IsNotEmpty()
  slotId: string;

  @IsDateString()
  @IsNotEmpty()
  startTime: string;

  @IsDateString()
  @IsNotEmpty()
  endTime: string;
}
