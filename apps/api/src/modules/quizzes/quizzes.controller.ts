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
import { QuizzesService } from './quizzes.service';
import { CreateQuizDto } from './dto/create-quiz.dto';
import { AutosaveAnswersDto } from './dto/autosave-answers.dto';
import { SubmitQuizAttemptDto } from './dto/submit-quiz-attempt.dto';
import { SupabaseJwtGuard } from '../auth/guards/supabase-jwt.guard';

@ApiTags('quizzes')
@Controller('quizzes')
@UseGuards(SupabaseJwtGuard)
@ApiBearerAuth()
export class QuizzesController {
  constructor(private readonly quizzesService: QuizzesService) {}

  @Post()
  @ApiOperation({ summary: 'Create auto-gradable quiz tied to a lesson' })
  async createQuiz(@Body() dto: CreateQuizDto) {
    return this.quizzesService.createQuiz(dto);
  }

  @Get('lesson/:lessonId')
  @ApiOperation({ summary: 'Get quizzes for a lesson' })
  async getLessonQuizzes(@Param('lessonId') lessonId: string) {
    return this.quizzesService.getLessonQuizzes(lessonId);
  }

  @Post(':id/start-attempt')
  @ApiOperation({ summary: 'Start a quiz attempt (enforces server-side max_attempts retry policy)' })
  async startAttempt(@Req() req: any, @Param('id') quizId: string) {
    return this.quizzesService.startAttempt(req.user.sub, quizId);
  }

  @Post('attempts/autosave')
  @ApiOperation({ summary: 'Autosave answers per-question continuously' })
  async autosaveAnswers(@Req() req: any, @Body() dto: AutosaveAnswersDto) {
    return this.quizzesService.autosaveAnswers(req.user.sub, dto);
  }

  @Post('attempts/submit')
  @ApiOperation({ summary: 'Submit attempt for server-side auto-grading and pass/fail evaluation' })
  async submitAttempt(@Req() req: any, @Body() dto: SubmitQuizAttemptDto) {
    return this.quizzesService.submitAttempt(req.user.sub, dto);
  }

  @Get(':id/my-attempts')
  @ApiOperation({ summary: 'Get quiz attempt history for logged-in student' })
  async getMyAttempts(@Req() req: any, @Param('id') quizId: string) {
    return this.quizzesService.getMyQuizAttempts(req.user.sub, quizId);
  }
}
