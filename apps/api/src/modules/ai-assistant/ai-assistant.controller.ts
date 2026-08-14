import {
  BadRequestException,
  Body,
  Controller,
  Get,
  Post,
  Query,
} from '@nestjs/common';
import { AiAssistantService } from './ai-assistant.service';
import { AskAssistantDto } from './dto/ask-assistant.dto';

@Controller('ai-assistant')
export class AiAssistantController {
  constructor(private readonly aiAssistantService: AiAssistantService) {}

  @Post('ask')
  async askDiscipleAssistant(@Body() dto: AskAssistantDto) {
    return this.aiAssistantService.askDiscipleAssistant(dto);
  }

  @Get('test-isolation')
  async testCrossMentorIsolation(
    @Query('targetMentorId') targetMentorId?: string,
    @Query('competingMentorId') competingMentorId?: string,
  ) {
    if (!targetMentorId || !competingMentorId) {
      throw new BadRequestException('Both targetMentorId and competingMentorId query params are required.');
    }
    return this.aiAssistantService.testCrossMentorIsolation(targetMentorId, competingMentorId);
  }
}
