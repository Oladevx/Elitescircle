import { IsArray, IsNotEmpty, IsOptional, IsString, IsUUID } from 'class-validator';

export class SendNotificationDto {
  @IsUUID()
  @IsNotEmpty()
  userId: string;

  @IsString()
  @IsNotEmpty()
  type: string;

  @IsString()
  @IsNotEmpty()
  title: string;

  @IsString()
  @IsNotEmpty()
  body: string;

  @IsArray()
  @IsOptional()
  channels?: string[] = ['in_app', 'email', 'fcm_push'];

  @IsOptional()
  data?: Record<string, any>;
}
