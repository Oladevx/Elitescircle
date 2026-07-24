import {
  Controller,
  Post,
  Get,
  Body,
  Param,
  UseGuards,
  Req,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { ProgressService } from './progress.service';
import { UpdateVideoProgressDto } from './dto/update-video-progress.dto';
import { MarkLessonCompletedDto } from './dto/mark-completed.dto';
import { SupabaseJwtGuard } from '../auth/guards/supabase-jwt.guard';

@ApiTags('progress')
@Controller('progress')
@UseGuards(SupabaseJwtGuard)
@ApiBearerAuth()
export class ProgressController {
  constructor(private readonly progressService: ProgressService) {}

  @Post('video')
  @ApiOperation({ summary: 'Update video/audio watch seconds & percentage (auto-completes at >= 90%)' })
  async updateVideoProgress(@Req() req: any, @Body() dto: UpdateVideoProgressDto) {
    return this.progressService.updateVideoProgress(req.user.sub, dto);
  }

  @Post('mark-read')
  @ApiOperation({ summary: 'Explicitly mark PDF / slides / text lesson as completed' })
  async markLessonCompleted(@Req() req: any, @Body() dto: MarkLessonCompletedDto) {
    return this.progressService.markLessonCompleted(req.user.sub, dto);
  }

  @Get('program/:programId')
  @ApiOperation({ summary: 'Get student program-level completion percentage and lesson progress list' })
  async getProgramProgress(@Req() req: any, @Param('programId') programId: string) {
    return this.progressService.getProgramProgress(req.user.sub, programId);
  }
}
