import { Type } from 'class-transformer';
import { IsArray, IsDateString, IsInt, IsNotEmpty, IsString, Min, ValidateNested } from 'class-validator';

export class TicketTierDto {
  @IsString()
  @IsNotEmpty()
  tierName: string;

  @IsInt()
  @Min(0)
  priceCents: number;

  @IsInt()
  @Min(1)
  totalCapacity: number;
}

export class CreateEventDto {
  @IsString()
  @IsNotEmpty()
  title: string;

  @IsString()
  description?: string;

  @IsString()
  @IsNotEmpty()
  location: string;

  @IsDateString()
  @IsNotEmpty()
  startTime: string;

  @IsDateString()
  @IsNotEmpty()
  endTime: string;

  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => TicketTierDto)
  tiers: TicketTierDto[];
}
