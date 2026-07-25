import { IsInt, IsNotEmpty, IsString, Max, Min } from 'class-validator';

export class CreateAvailabilitySlotDto {
  @IsInt()
  @Min(0)
  @Max(6)
  dayOfWeek: number; // 0=Sun, 1=Mon...

  @IsString()
  @IsNotEmpty()
  startTime: string; // '10:00'

  @IsString()
  @IsNotEmpty()
  endTime: string; // '11:00'

  @IsString()
  @IsNotEmpty()
  timezone: string; // 'America/New_York' or 'UTC'

  @IsInt()
  @Min(15)
  @Max(240)
  slotDurationMinutes: number;
}
