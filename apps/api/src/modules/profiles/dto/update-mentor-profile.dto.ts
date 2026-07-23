import { IsString, IsOptional, IsArray, IsUrl, MaxLength, ArrayMaxSize } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class UpdateMentorProfileDto {
  @ApiProperty({ description: 'Ministry or Organization Name', required: false })
  @IsString()
  @IsOptional()
  @MaxLength(100)
  ministryName?: string;

  @ApiProperty({ description: 'Bio / About Ministry (max 1000 chars)', required: false })
  @IsString()
  @IsOptional()
  @MaxLength(1000)
  bio?: string;

  @ApiProperty({ description: 'Testimonial statements (max 5 items)', type: [String], required: false })
  @IsArray()
  @IsString({ each: true })
  @ArrayMaxSize(5)
  @IsOptional()
  testimonies?: string[];

  @ApiProperty({ description: 'Social Media Links (Key-Value map)', required: false })
  @IsOptional()
  socialLinks?: Record<string, string>;

  @ApiProperty({ description: 'Avatar / Profile photo URL', required: false })
  @IsString()
  @IsOptional()
  avatarUrl?: string;
}

export class SubmitVerificationDto {
  @ApiProperty({ description: 'Credentials, reference contacts, or ordination details' })
  @IsString()
  @MaxLength(2000)
  referenceDetails: string;
}

export class UpdateStudentProfileDto {
  @ApiProperty({ description: 'Display Name', required: false })
  @IsString()
  @IsOptional()
  @MaxLength(100)
  displayName?: string;

  @ApiProperty({ description: 'Avatar URL', required: false })
  @IsString()
  @IsOptional()
  avatarUrl?: string;

  @ApiProperty({ description: 'Timezone identifier (e.g. UTC, Africa/Lagos)', required: false })
  @IsString()
  @IsOptional()
  timezone?: string;

  @ApiProperty({ description: 'Short bio for community context (max 300 chars)', required: false })
  @IsString()
  @IsOptional()
  @MaxLength(300)
  bio?: string;
}
