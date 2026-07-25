import {
  Body,
  Controller,
  Get,
  Param,
  Post,
} from '@nestjs/common';
import { AiStudyCompanionService } from './ai-study-companion.service';
import { GenerateStudyMaterialsDto } from './dto/generate-study-materials.dto';

@Controller('ai-study')
export class AiStudyCompanionController {
  constructor(
    private readonly aiStudyCompanionService: AiStudyCompanionService,
  ) {}

  @Get('lesson/:lessonId')
  async getLessonStudyMaterials(@Param('lessonId') lessonId: string) {
    return this.aiStudyCompanionService.getLessonStudyMaterials(lessonId);
  }

  @Post('generate')
  async generateAndCacheMaterials(@Body() dto: GenerateStudyMaterialsDto) {
    return this.aiStudyCompanionService.generateAndCacheMaterials(dto);
  }
}
