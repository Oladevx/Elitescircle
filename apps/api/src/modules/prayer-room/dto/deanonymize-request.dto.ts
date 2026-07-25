import { IsNotEmpty, IsString, MinLength } from 'class-validator';

export class DeanonymizeRequestDto {
  @IsString()
  @IsNotEmpty()
  @MinLength(5)
  reason: string;
}
