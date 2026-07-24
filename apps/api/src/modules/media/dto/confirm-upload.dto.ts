import { IsUUID, IsString, IsNotEmpty } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class ConfirmUploadDto {
  @ApiProperty({ description: 'Media Asset UUID' })
  @IsUUID()
  assetId: string;

  @ApiProperty({ description: 'Storage File Key in R2' })
  @IsString()
  @IsNotEmpty()
  fileKey: string;
}
