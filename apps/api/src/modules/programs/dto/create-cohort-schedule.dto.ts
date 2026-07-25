import {
  IsString,
  IsNotEmpty,
  IsInt,
  Min,
  Max,
  IsOptional,
  Matches,
} from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class CreateCohortScheduleDto {
  @ApiProperty({ description: 'Cohort Name (e.g. Fall 2026 Cohort)' })
  @IsString()
  @IsNotEmpty()
  cohortName: string;

  @ApiProperty({ description: 'Start date (YYYY-MM-DD)' })
  @IsString()
  @IsNotEmpty()
  @Matches(/^\d{4}-\d{2}-\d{2}$/, { message: 'startDate must be in YYYY-MM-DD format' })
  startDate: string;

  @ApiProperty({ description: 'Duration in weeks', default: 8 })
  @IsInt()
  @Min(1)
  @Max(52)
  durationWeeks: number;

  @ApiProperty({ description: 'Day of week (1=Monday, 7=Sunday)', default: 1 })
  @IsInt()
  @Min(1)
  @Max(7)
  meetingDayOfWeek: number;

  @ApiProperty({ description: 'Meeting start time (HH:MM in 24hr format)', default: '19:00' })
  @IsString()
  @Matches(/^([01]\d|2[0-3]):[0-5]\d$/, { message: 'meetingStartTime must be HH:MM in 24hr format' })
  meetingStartTime: string;

  @ApiProperty({ description: 'Meeting end time (HH:MM in 24hr format)', default: '20:30' })
  @IsString()
  @Matches(/^([01]\d|2[0-3]):[0-5]\d$/, { message: 'meetingEndTime must be HH:MM in 24hr format' })
  meetingEndTime: string;

  @ApiProperty({ description: 'Explicit timezone string (e.g. Africa/Lagos, America/New_York)', default: 'UTC' })
  @IsString()
  @IsNotEmpty()
  timezone: string;

  @ApiProperty({ description: 'Maximum student capacity for cohort', default: 25 })
  @IsInt()
  @Min(1)
  maxCapacity: number;
}

export class UpdateCohortScheduleDto {
  @ApiProperty({ description: 'Cohort Name', required: false })
  @IsString()
  @IsOptional()
  cohortName?: string;

  @ApiProperty({ description: 'Meeting start time (HH:MM)', required: false })
  @IsString()
  @IsOptional()
  @Matches(/^([01]\d|2[0-3]):[0-5]\d$/)
  meetingStartTime?: string;

  @ApiProperty({ description: 'Meeting end time (HH:MM)', required: false })
  @IsString()
  @IsOptional()
  @Matches(/^([01]\d|2[0-3]):[0-5]\d$/)
  meetingEndTime?: string;

  @ApiProperty({ description: 'Day of week (1-7)', required: false })
  @IsInt()
  @Min(1)
  @Max(7)
  @IsOptional()
  meetingDayOfWeek?: number;

  @ApiProperty({ description: 'Explicit timezone string', required: false })
  @IsString()
  @IsOptional()
  timezone?: string;
}
