import {
  Injectable,
  Logger,
  BadRequestException,
  NotFoundException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';
import { CreateQuizDto } from './dto/create-quiz.dto';
import { AutosaveAnswersDto } from './dto/autosave-answers.dto';
import { SubmitQuizAttemptDto } from './dto/submit-quiz-attempt.dto';

@Injectable()
export class QuizzesService {
  private readonly logger = new Logger(QuizzesService.name);
  private supabase: SupabaseClient;

  constructor(private readonly configService: ConfigService) {
    const supabaseUrl = this.configService.get<string>('SUPABASE_URL', '');
    const serviceRoleKey = this.configService.get<string>(
      'SUPABASE_SERVICE_ROLE_KEY',
      '',
    );
    this.supabase = createClient(supabaseUrl, serviceRoleKey);
  }

  async createQuiz(dto: CreateQuizDto): Promise<any> {
    const { data, error } = await this.supabase
      .from('quizzes')
      .insert({
        lesson_id: dto.lessonId,
        title: dto.title,
        questions: dto.questions,
        pass_percentage: dto.passPercentage || 70,
        max_attempts: dto.maxAttempts || 0,
      })
      .select()
      .single();

    if (error) {
      throw new BadRequestException(`Failed to create quiz: ${error.message}`);
    }

    this.logger.log(`Created quiz ${data.id} for lesson ${dto.lessonId}`);
    return data;
  }

  async getLessonQuizzes(lessonId: string): Promise<any[]> {
    const { data, error } = await this.supabase
      .from('quizzes')
      .select('*')
      .eq('lesson_id', lessonId);

    if (error) {
      throw new BadRequestException(`Failed to fetch quizzes: ${error.message}`);
    }

    return data || [];
  }

  async startAttempt(studentId: string, quizId: string): Promise<any> {
    const { data: quiz, error: quizError } = await this.supabase
      .from('quizzes')
      .select('*')
      .eq('id', quizId)
      .single();

    if (quizError || !quiz) {
      throw new NotFoundException('Quiz not found');
    }

    // SERVER-SIDE RETRY POLICY ENFORCEMENT
    const { data: existingAttempts } = await this.supabase
      .from('quiz_attempts')
      .select('attempt_number')
      .eq('quiz_id', quizId)
      .eq('student_id', studentId)
      .order('attempt_number', { ascending: false });

    const attemptsCount = existingAttempts ? existingAttempts.length : 0;

    if (quiz.max_attempts > 0 && attemptsCount >= quiz.max_attempts) {
      throw new BadRequestException(
        `QUIZ_MAX_ATTEMPTS_EXHAUSTED: You have reached the maximum allowed attempts (${quiz.max_attempts}) for this quiz.`,
      );
    }

    const nextAttemptNumber = attemptsCount + 1;

    const { data: attempt, error: insertError } = await this.supabase
      .from('quiz_attempts')
      .insert({
        quiz_id: quizId,
        student_id: studentId,
        attempt_number: nextAttemptNumber,
        answers: {},
        status: 'in_progress',
      })
      .select()
      .single();

    if (insertError) {
      throw new BadRequestException(`Failed to start quiz attempt: ${insertError.message}`);
    }

    this.logger.log(`Student ${studentId} started attempt ${nextAttemptNumber} for quiz ${quizId}`);
    return attempt;
  }

  async autosaveAnswers(studentId: string, dto: AutosaveAnswersDto): Promise<any> {
    const { data: attempt, error: fetchError } = await this.supabase
      .from('quiz_attempts')
      .select('*')
      .eq('id', dto.attemptId)
      .eq('student_id', studentId)
      .single();

    if (fetchError || !attempt) {
      throw new NotFoundException('Quiz attempt not found');
    }

    if (attempt.status === 'submitted') {
      throw new BadRequestException('Cannot autosave answers on a submitted quiz attempt');
    }

    // Merge existing answers with new answers map
    const mergedAnswers = {
      ...(attempt.answers || {}),
      ...dto.answers,
    };

    const { data: updatedAttempt, error: updateError } = await this.supabase
      .from('quiz_attempts')
      .update({
        answers: mergedAnswers,
        updated_at: new Date().toISOString(),
      })
      .eq('id', dto.attemptId)
      .select()
      .single();

    if (updateError) {
      throw new BadRequestException(`Failed to autosave quiz answers: ${updateError.message}`);
    }

    return updatedAttempt;
  }

  async submitAttempt(studentId: string, dto: SubmitQuizAttemptDto): Promise<any> {
    const { data: attempt, error: fetchError } = await this.supabase
      .from('quiz_attempts')
      .select('*, quizzes(*)')
      .eq('id', dto.attemptId)
      .eq('student_id', studentId)
      .single();

    if (fetchError || !attempt) {
      throw new NotFoundException('Quiz attempt not found');
    }

    const quiz = attempt.quizzes;
    const finalAnswers = {
      ...(attempt.answers || {}),
      ...(dto.answers || {}),
    };

    // SERVER-SIDE AUTO-GRADING ENGINE
    const questions: any[] = quiz.questions || [];
    let correctCount = 0;

    for (const q of questions) {
      const selectedIndex = finalAnswers[q.id];
      if (selectedIndex !== undefined && selectedIndex === q.correctOptionIndex) {
        correctCount += 1;
      }
    }

    const totalQuestions = questions.length;
    const scorePercentage = totalQuestions > 0 ? Math.round((correctCount / totalQuestions) * 100) : 100;
    const passed = scorePercentage >= (quiz.pass_percentage || 70);

    const { data: gradedAttempt, error: updateError } = await this.supabase
      .from('quiz_attempts')
      .update({
        answers: finalAnswers,
        score_percentage: scorePercentage,
        passed,
        status: 'submitted',
        submitted_at: new Date().toISOString(),
        updated_at: new Date().toISOString(),
      })
      .eq('id', dto.attemptId)
      .select()
      .single();

    if (updateError) {
      throw new BadRequestException(`Failed to grade quiz attempt: ${updateError.message}`);
    }

    this.logger.log(`Student ${studentId} completed quiz ${quiz.id}: Score ${scorePercentage}% (${passed ? 'PASSED' : 'FAILED'})`);
    return {
      attempt: gradedAttempt,
      scorePercentage,
      passed,
      correctCount,
      totalQuestions,
      explanationBreakdown: questions.map((q) => ({
        questionId: q.id,
        prompt: q.prompt,
        userOptionIndex: finalAnswers[q.id],
        correctOptionIndex: q.correctOptionIndex,
        isCorrect: finalAnswers[q.id] === q.correctOptionIndex,
        explanation: q.explanation || '',
      })),
    };
  }

  async getMyQuizAttempts(studentId: string, quizId: string): Promise<any[]> {
    const { data, error } = await this.supabase
      .from('quiz_attempts')
      .select('*')
      .eq('quiz_id', quizId)
      .eq('student_id', studentId)
      .order('attempt_number', { ascending: false });

    if (error) {
      throw new BadRequestException(`Failed to fetch quiz attempts: ${error.message}`);
    }

    return data || [];
  }
}
