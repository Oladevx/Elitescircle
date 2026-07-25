import { Module } from '@nestjs/common';
import { AiStudyCompanionController } from './ai-study-companion.controller';
import { AiStudyCompanionService } from './ai-study-companion.service';

@Module({
  controllers: [AiStudyCompanionController],
  providers: [AiStudyCompanionService],
  exports: [AiStudyCompanionService],
})
export class AiStudyCompanionModule {}
