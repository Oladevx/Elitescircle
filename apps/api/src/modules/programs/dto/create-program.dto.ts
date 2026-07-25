import {
  IsString,
  IsNotEmpty,
  IsEnum,
  IsInt,
  Min,
  IsOptional,
  MaxLength,
} from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export enum ProgramTypeEnum {
  COHORT = 'cohort',
  SELF_PACED = 'self_paced',
  ONE_ON_ONE = 'one_on_one',
}

export enum ProgramStatusEnum {
  DRAFT = 'draft',
  PUBLISHED = 'published',
  FULL = 'full',
  CLOSED = 'closed',
  ARCHIVED = 'archived',
}

export class CreateProgramDto {
  @ApiProperty({ description: 'Program Title (max 120 chars)' })
  @IsString()
  @IsNotEmpty()
  @MaxLength(120)
  title: string;

  @ApiProperty({ description: 'Program Description' })
  @IsString()
  @IsNotEmpty()
  @MaxLength(2000)
  description: string;

  @ApiProperty({ enum: ProgramTypeEnum, default: ProgramTypeEnum.COHORT })
  @IsEnum(ProgramTypeEnum)
  type: ProgramTypeEnum;

  @ApiProperty({ description: 'Price in cents (0 for free programs)', default: 0 })
  @IsInt()
  @Min(0)
  priceCents: number;

  @ApiProperty({ description: 'Currency code', default: 'USD' })
  @IsString()
  @IsOptional()
  currency?: string;

  @ApiProperty({ description: 'Maximum students allowed (Required for cohort type)', required: false })
  @IsInt()
  @Min(1)
  @IsOptional()
  maxStudents?: number;

  @ApiProperty({ description: 'Duration in days', required: false })
  @IsInt()
  @Min(1)
  @IsOptional()
  durationDays?: number;
}

export class UpdateProgramDto {
  @ApiProperty({ description: 'Program Title', required: false })
  @IsString()
  @IsOptional()
  @MaxLength(120)
  title?: string;

  @ApiProperty({ description: 'Program Description', required: false })
  @IsString()
  @IsOptional()
  @MaxLength(2000)
  description?: string;

  @ApiProperty({ description: 'Price in cents', required: false })
  @IsInt()
  @Min(0)
  @IsOptional()
  priceCents?: number;

  @ApiProperty({ description: 'Max students allowed', required: false })
  @IsInt()
  @Min(1)
  @IsOptional()
  maxStudents?: number;

  @ApiProperty({ description: 'Duration in days', required: false })
  @IsInt()
  @Min(1)
  @IsOptional()
  durationDays?: number;
}
