import { IsEmail, IsNotEmpty, IsOptional, IsString, IsEnum } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export enum UserRoleEnum {
  STUDENT = 'student',
  MENTOR = 'mentor',
  ADMIN = 'admin',
}

export class SyncUserDto {
  @ApiProperty({ description: 'Supabase User UUID' })
  @IsString()
  @IsNotEmpty()
  userId: string;

  @ApiProperty({ description: 'User Email Address' })
  @IsEmail()
  @IsNotEmpty()
  email: string;

  @ApiProperty({ description: 'Display Name', required: false })
  @IsString()
  @IsOptional()
  displayName?: string;

  @ApiProperty({ enum: UserRoleEnum, default: UserRoleEnum.STUDENT })
  @IsEnum(UserRoleEnum)
  @IsOptional()
  role?: UserRoleEnum;
}

export class RoleUpgradeRequestDto {
  @ApiProperty({ description: 'Reason or testimony for applying to become a mentor' })
  @IsString()
  @IsNotEmpty()
  reason: string;

  @ApiProperty({ description: 'Ministry or organization name', required: false })
  @IsString()
  @IsOptional()
  ministryName?: string;
}
