import { IsEnum, IsNotEmpty, IsString, IsUUID } from 'class-validator';

export enum ContentType {
  DISCUSSION = 'discussion',
  TESTIMONY = 'testimony',
  ANNOUNCEMENT = 'announcement',
}

export class CreateDiscussionDto {
  @IsUUID()
  @IsNotEmpty()
  mentorshipId: string;

  @IsEnum(ContentType)
  @IsNotEmpty()
  type: ContentType;

  @IsString()
  @IsNotEmpty()
  body: string;
}
