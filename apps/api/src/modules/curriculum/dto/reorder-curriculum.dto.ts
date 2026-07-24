import { IsUUID, IsArray, ArrayMinSize } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class ReorderModulesDto {
  @ApiProperty({ description: 'Program UUID' })
  @IsUUID()
  programId: string;

  @ApiProperty({ description: 'Ordered list of module UUIDs', type: [String] })
  @IsArray()
  @ArrayMinSize(1)
  @IsUUID('4', { each: true })
  moduleIds: string[];
}

export class ReorderLessonsDto {
  @ApiProperty({ description: 'Parent Module UUID' })
  @IsUUID()
  moduleId: string;

  @ApiProperty({ description: 'Ordered list of lesson UUIDs', type: [String] })
  @IsArray()
  @ArrayMinSize(1)
  @IsUUID('4', { each: true })
  lessonIds: string[];
}
