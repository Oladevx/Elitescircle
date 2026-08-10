import { Module } from '@nestjs/common';
import { ProgramsController } from './programs.controller';
import { ProgramsService } from './programs.service';
import { MentorSubscriptionsModule } from '../mentor-subscriptions/mentor-subscriptions.module';

@Module({
  imports: [MentorSubscriptionsModule],
  controllers: [ProgramsController],
  providers: [ProgramsService],
  exports: [ProgramsService],
})
export class ProgramsModule {}
