import { IsUUID, IsString, IsNotEmpty, IsOptional } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class CreateModuleDto {
  @ApiProperty({ description: 'Program UUID' })
  @IsUUID()
  programId: string;

  @ApiProperty({ description: 'Module Title' })
  @IsString()
  @IsNotEmpty()
  title: string;

  @ApiProperty({ description: 'Module Description', required: false })
  @IsString()
  @IsOptional()
  description?: string;
}

export class UpdateModuleDto {
  @ApiProperty({ description: 'Module Title', required: false })
  @IsString()
  @IsOptional()
  title?: string;

  @ApiProperty({ description: 'Module Description', required: false })
  @IsString()
  @IsOptional()
  description?: string;
}
