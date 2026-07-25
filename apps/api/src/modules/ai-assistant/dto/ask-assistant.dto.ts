import { IsNotEmpty, IsString, IsUUID } from 'class-validator';

export class AskAssistantDto {
  @IsUUID()
  @IsNotEmpty()
  mentorId: string;

  @IsString()
  @IsNotEmpty()
  question: string;
}
