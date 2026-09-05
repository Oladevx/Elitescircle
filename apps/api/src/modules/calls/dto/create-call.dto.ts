import { IsNotEmpty, IsUUID } from 'class-validator';

export class CreateCallDto {
  @IsUUID()
  @IsNotEmpty()
  calleeId: string;
}
