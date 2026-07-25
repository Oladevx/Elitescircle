import {
  Body,
  Controller,
  Post,
  Request,
} from '@nestjs/common';
import { AiPrayerSermonService } from './ai-prayer-sermon.service';
import { PrayerRequestAiDto } from './dto/prayer-request-ai.dto';
import { SearchSermonsDto } from './dto/search-sermons.dto';

@Controller('ai-prayer')
export class AiPrayerSermonController {
  constructor(
    private readonly aiPrayerSermonService: AiPrayerSermonService,
  ) {}

  @Post('generate')
  async generatePrayerPoints(
    @Request() req: any,
    @Body() dto: PrayerRequestAiDto,
  ) {
    const userId = req.user?.id || 'demo-user-id';
    const userTier = req.user?.tier || 'starter';
    return this.aiPrayerSermonService.generatePrayerPoints(userId, userTier, dto);
  }

  @Post('sermon-search')
  async searchEntitledSermons(
    @Request() req: any,
    @Body() dto: SearchSermonsDto,
  ) {
    const userId = req.user?.id || 'demo-user-id';
    const userTier = req.user?.tier || 'starter';
    return this.aiPrayerSermonService.searchEntitledSermons(userId, userTier, dto);
  }
}
