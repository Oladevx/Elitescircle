import { Controller, Post, Body, BadRequestException } from '@nestjs/common';
import { AiService } from './ai.service';

@Controller('api/v1/ai')
export class AiController {
  constructor(private readonly aiService: AiService) {}

  @Post('disciple-assistant')
  async askDiscipleAssistant(@Body() body: { question: string }) {
    if (!body.question) throw new BadRequestException('question param required');
    return this.aiService.askDiscipleAssistant(body.question);
  }

  @Post('summarize-lesson')
  async summarizeLesson(@Body() body: { lessonId: string; textContent: string }) {
    if (!body.lessonId || !body.textContent) throw new BadRequestException('lessonId and textContent required');
    return this.aiService.summarizeLesson(body.lessonId, body.textContent);
  }

  @Post('draft-prayer')
  async draftPrayer(@Body() body: { topic: string; category: string }) {
    if (!body.topic) throw new BadRequestException('topic param required');
    return this.aiService.draftPrayer(body.topic, body.category || 'general');
  }

  @Post('sermon-vector-search')
  async sermonVectorSearch(@Body() body: { query: string }) {
    if (!body.query) throw new BadRequestException('query param required');
    return this.aiService.sermonVectorSearch(body.query);
  }
}
