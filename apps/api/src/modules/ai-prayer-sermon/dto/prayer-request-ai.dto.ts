import { IsNotEmpty, IsString } from 'class-validator';

export class PrayerRequestAiDto {
  @IsString()
  @IsNotEmpty()
  topicOrNeed: string;
}
