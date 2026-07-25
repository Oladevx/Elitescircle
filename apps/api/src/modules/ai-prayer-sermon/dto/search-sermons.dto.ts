import { IsNotEmpty, IsString } from 'class-validator';

export class SearchSermonsDto {
  @IsString()
  @IsNotEmpty()
  query: string;
}
