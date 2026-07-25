import {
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
    const mentorA = targetMentorId || 'mentor-1';
    const mentorB = competingMentorId || 'mentor-2';
    return this.aiAssistantService.testCrossMentorIsolation(mentorA, mentorB);
  }
}
