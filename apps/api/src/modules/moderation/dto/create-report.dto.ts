import { IsEnum, IsNotEmpty, IsString, IsUUID } from 'class-validator';

export enum TargetType {
  DISCUSSION = 'discussion',
  COMMENT = 'comment',
}

export class CreateReportDto {
  @IsEnum(TargetType)
  @IsNotEmpty()
  targetType: TargetType;

  @IsUUID()
  @IsNotEmpty()
  targetId: string;

  @IsString()
  @IsNotEmpty()
  reason: string;
}
