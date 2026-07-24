import { IsUUID, IsString, IsOptional } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class SubmitAssignmentDto {
  @ApiProperty({ description: 'Assignment UUID' })
  @IsUUID()
  assignmentId: string;

  @ApiProperty({ description: 'Student text response / reflection essay', required: false })
  @IsString()
  @IsOptional()
  textContent?: string;

  @ApiProperty({ description: 'Media Asset UUID if file was uploaded via Loop 19 pipeline', required: false })
  @IsUUID()
  @IsOptional()
  fileAssetId?: string;
}
