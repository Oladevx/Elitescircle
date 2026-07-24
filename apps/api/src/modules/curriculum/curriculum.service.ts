import { Injectable, Logger, BadRequestException, NotFoundException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';
import { CreateModuleDto, UpdateModuleDto } from './dto/create-module.dto';
import { CreateLessonDto, UpdateLessonDto } from './dto/create-lesson.dto';
import { ReorderModulesDto, ReorderLessonsDto } from './dto/reorder-curriculum.dto';

@Injectable()
export class CurriculumService {
  private readonly logger = new Logger(CurriculumService.name);
  private supabase: SupabaseClient;

  constructor(private readonly configService: ConfigService) {
    const supabaseUrl = this.configService.get<string>('SUPABASE_URL', '');
    const serviceRoleKey = this.configService.get<string>(
      'SUPABASE_SERVICE_ROLE_KEY',
      '',
    );
    this.supabase = createClient(supabaseUrl, serviceRoleKey);
  }

  // ── Module Methods ───────────────────────────────────────────────────────

  async createModule(mentorId: string, dto: CreateModuleDto): Promise<any> {
    // Get max order_index for this program
    const { data: existingModules } = await this.supabase
      .from('modules')
      .select('order_index')
      .eq('program_id', dto.programId)
      .order('order_index', { ascending: false })
      .limit(1);

    const nextOrder = existingModules && existingModules.length > 0 ? existingModules[0].order_index + 1 : 0;

    const { data, error } = await this.supabase
      .from('modules')
      .insert({
        program_id: dto.programId,
        title: dto.title,
        description: dto.description || null,
        order_index: nextOrder,
      })
      .select()
      .single();

    if (error) {
      throw new BadRequestException(`Failed to create module: ${error.message}`);
    }

    this.logger.log(`Mentor ${mentorId} created module ${data.id} in program ${dto.programId}`);
    return data;
  }

  async getProgramModules(programId: string): Promise<any[]> {
    const { data, error } = await this.supabase
      .from('modules')
      .select('*, lessons(*)')
      .eq('program_id', programId)
      .eq('is_archived', false)
      .order('order_index', { ascending: true });

    if (error) {
      throw new BadRequestException(`Failed to fetch modules: ${error.message}`);
    }

    return data || [];
  }

  async updateModule(moduleId: string, dto: UpdateModuleDto): Promise<any> {
    const { data, error } = await this.supabase
      .from('modules')
      .update({
        ...dto,
        updated_at: new Date().toISOString(),
      })
      .eq('id', moduleId)
      .select()
      .single();

    if (error) {
      throw new BadRequestException(`Failed to update module: ${error.message}`);
    }

    return data;
  }

  async reorderModules(dto: ReorderModulesDto): Promise<{ success: boolean }> {
    const { error } = await this.supabase.rpc('reorder_modules_atomic', {
      p_program_id: dto.programId,
      p_module_ids: dto.moduleIds,
    });

    if (error) {
      throw new BadRequestException(`Failed to reorder modules: ${error.message}`);
    }

    return { success: true };
  }

  async deleteModuleSafe(moduleId: string): Promise<any> {
    const { data, error } = await this.supabase.rpc('delete_module_safe', {
      p_module_id: moduleId,
    });

    if (error) {
      throw new BadRequestException(`Failed to delete/archive module: ${error.message}`);
    }

    return data;
  }

  // ── Lesson Methods ───────────────────────────────────────────────────────

  async createLesson(dto: CreateLessonDto): Promise<any> {
    const { data: existingLessons } = await this.supabase
      .from('lessons')
      .select('order_index')
      .eq('module_id', dto.moduleId)
      .order('order_index', { ascending: false })
      .limit(1);

    const nextOrder = existingLessons && existingLessons.length > 0 ? existingLessons[0].order_index + 1 : 0;

    const { data, error } = await this.supabase
      .from('lessons')
      .insert({
        module_id: dto.moduleId,
        title: dto.title,
        description: dto.description || null,
        content_type: dto.contentType,
        order_index: nextOrder,
        drip_available_at: dto.dripAvailableAt || null,
        duration_seconds: dto.durationSeconds || 0,
      })
      .select()
      .single();

    if (error) {
      throw new BadRequestException(`Failed to create lesson: ${error.message}`);
    }

    return data;
  }

  async updateLesson(lessonId: string, dto: UpdateLessonDto): Promise<any> {
    const { data, error } = await this.supabase
      .from('lessons')
      .update({
        ...dto,
        updated_at: new Date().toISOString(),
      })
      .eq('id', lessonId)
      .select()
      .single();

    if (error) {
      throw new BadRequestException(`Failed to update lesson: ${error.message}`);
    }

    return data;
  }

  async reorderLessons(dto: ReorderLessonsDto): Promise<{ success: boolean }> {
    const { error } = await this.supabase.rpc('reorder_lessons_atomic', {
      p_module_id: dto.moduleId,
      p_lesson_ids: dto.lessonIds,
    });

    if (error) {
      throw new BadRequestException(`Failed to reorder lessons: ${error.message}`);
    }

    return { success: true };
  }

  async deleteLesson(lessonId: string): Promise<{ success: boolean }> {
    const { error } = await this.supabase
      .from('lessons')
      .delete()
      .eq('id', lessonId);

    if (error) {
      // If student progress references it, soft archive instead
      await this.supabase
        .from('lessons')
        .update({ is_archived: true })
        .eq('id', lessonId);
    }

    return { success: true };
  }
}
