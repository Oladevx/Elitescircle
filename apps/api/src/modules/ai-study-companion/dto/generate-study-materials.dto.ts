import { IsNotEmpty, IsString, IsUUID } from 'class-validator';

export class GenerateStudyMaterialsDto {
  @IsUUID()
  @IsNotEmpty()
  lessonId: string;

  @IsUUID()
  @IsNotEmpty()
  mentorId: string;

  @IsString()
  @IsNotEmpty()
  lessonTitle: string;

  @IsString()
  @IsNotEmpty()
  lessonContent: string;
}
