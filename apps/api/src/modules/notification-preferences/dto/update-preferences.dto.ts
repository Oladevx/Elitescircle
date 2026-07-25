import { Type } from 'class-transformer';
import { IsArray, IsBoolean, IsEnum, IsNotEmpty, ValidateNested } from 'class-validator';

export enum NotificationCategory {
  TRANSACTIONAL = 'transactional',
  ANNOUNCEMENTS = 'announcements',
  COMMUNITY_ACTIVITY = 'community_activity',
  SESSION_REMINDERS = 'session_reminders',
  MARKETING = 'marketing',
}

export class CategoryPreferenceDto {
  @IsEnum(NotificationCategory)
  category: NotificationCategory;

  @IsBoolean()
  channelInApp: boolean;

  @IsBoolean()
  channelEmail: boolean;

  @IsBoolean()
  channelPush: boolean;

  @IsBoolean()
  channelSms: boolean;
}

export class UpdatePreferencesDto {
  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => CategoryPreferenceDto)
  preferences: CategoryPreferenceDto[];
}
