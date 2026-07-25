import { IsNotEmpty, IsUrl } from 'class-validator';

export class SetOverrideUrlDto {
  @IsUrl()
  @IsNotEmpty()
  overrideUrl: string;
}
