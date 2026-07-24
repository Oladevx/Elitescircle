import {
  Injectable,
  Logger,
  BadRequestException,
  NotFoundException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';
import { UpdateVideoProgressDto } from './dto/update-video-progress.dto';
import { MarkLessonCompletedDto } from './dto/mark-completed.dto';

@Injectable()
export class ProgressService {
  private readonly logger = new Logger(ProgressService.name);
  private supabase: SupabaseClient;

  constructor(private readonly configService: ConfigService) {
    const supabaseUrl = this.configService.get<string>('SUPABASE_URL', '');
    const serviceRoleKey = this.configService.get<string>(
      'SUPABASE_SERVICE_ROLE_KEY',
      '',
    );
    this.supabase = createClient(supabaseUrl, serviceRoleKey);
  }

  async updateVideoProgress(studentId: string, dto: UpdateVideoProgressDto): Promise<any> {
    const watchPct = Math.min(
      100,
      Math.round((dto.watchSeconds / dto.durationSeconds) * 100),
    );

    // Auto-complete rule for video/audio: watched >= 90%
    const isCompleted = watchPct >= 90;
    const status = isCompleted ? 'completed' : 'in_progress';
    const completedAt = isCompleted ? new Date().toISOString() : null;

    // Upsert student progress record
    const { data: existingProgress } = await this.supabase
      .from('student_progress')
      .select('*')
      .eq('student_id', studentId)
      .eq('lesson_id', dto.lessonId)
      .single();

    let resultData: any;

    if (existingProgress) {
      // Don't downgrade completed status if already completed
      const newStatus = existingProgress.status === 'completed' ? 'completed' : status;
      const newCompletedAt = existingProgress.completed_at || completedAt;

      const { data, error } = await this.supabase
        .from('student_progress')
        .update({
          watch_seconds: Math.max(existingProgress.watch_seconds, dto.watchSeconds),
          watch_percentage: Math.max(existingProgress.watch_percentage, watchPct),
          status: newStatus,
          completed_at: newCompletedAt,
          updated_at: new Date().toISOString(),
        })
        .eq('id', existingProgress.id)
        .select()
        .single();

      if (error) throw new BadRequestException(`Failed to update video progress: ${error.message}`);
      resultData = data;
    } else {
      const { data, error } = await this.supabase
        .from('student_progress')
        .insert({
          student_id: studentId,
          lesson_id: dto.lessonId,
          watch_seconds: dto.watchSeconds,
          watch_percentage: watchPct,
          status,
          completed_at: completedAt,
        })
        .select()
        .single();

      if (error) throw new BadRequestException(`Failed to record video progress: ${error.message}`);
      resultData = data;
    }

    this.logger.log(`Student ${studentId} updated video progress on lesson ${dto.lessonId}: ${watchPct}% (Status: ${resultData.status})`);
    return resultData;
  }

  async markLessonCompleted(studentId: string, dto: MarkLessonCompletedDto): Promise<any> {
    const now = new Date().toISOString();

    const { data: existingProgress } = await this.supabase
      .from('student_progress')
      .select('*')
      .eq('student_id', studentId)
      .eq('lesson_id', dto.lessonId)
      .single();

    if (existingProgress) {
      const { data, error } = await this.supabase
        .from('student_progress')
        .update({
          watch_percentage: 100,
          status: 'completed',
          completed_at: existingProgress.completed_at || now,
          updated_at: now,
        })
        .eq('id', existingProgress.id)
        .select()
        .single();

      if (error) throw new BadRequestException(`Failed to mark lesson completed: ${error.message}`);
      return data;
    }

    const { data, error } = await this.supabase
      .from('student_progress')
      .insert({
        student_id: studentId,
        lesson_id: dto.lessonId,
        watch_seconds: 0,
        watch_percentage: 100,
        status: 'completed',
        completed_at: now,
      })
      .select()
      .single();

    if (error) throw new BadRequestException(`Failed to record lesson completion: ${error.message}`);
    return data;
  }

  async getProgramProgress(studentId: string, programId: string): Promise<{ completionPercentage: number; progressRoster: any[] }> {
    // Call DB function get_program_completion_percentage
    const { data: pctData, error: pctError } = await this.supabase.rpc(
      'get_program_completion_percentage',
      {
        p_student_id: studentId,
        p_program_id: programId,
      },
    );

    const completionPercentage = pctError ? 0 : pctData || 0;

    // Fetch detailed per-lesson progress list
    const { data: roster, error: rosterError } = await this.supabase
      .from('student_progress')
      .select('*, lessons!inner(id, title, content_type, module_id, modules!inner(program_id))')
      .eq('student_id', studentId)
      .eq('lessons.modules.program_id', programId);

    return {
      completionPercentage,
      progressRoster: rosterError ? [] : roster || [],
    };
  }
}
