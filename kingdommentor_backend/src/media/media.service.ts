import { Injectable, BadRequestException, ForbiddenException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';
import { StorageService } from '../storage/storage.service';

@Injectable()
export class MediaService {
  private supabase: SupabaseClient;

  constructor(
    private configService: ConfigService,
    private storageService: StorageService,
  ) {
    const url = this.configService.get<string>('SUPABASE_URL') || 'https://placeholder.supabase.co';
    const serviceKey = this.configService.get<string>('SUPABASE_SERVICE_ROLE_KEY') || 'placeholder-service-key';
    this.supabase = createClient(url, serviceKey);
  }

  async getPresignedPlaybackUrl(userId: string, lessonId: string): Promise<{ playbackUrl: string; contentType: string }> {
    // 1. Fetch lesson & program ID
    const { data: lesson, error } = await this.supabase
      .from('curriculum_lessons')
      .select('r2_storage_key, content_type, is_preview, program_id')
      .eq('id', lessonId)
      .single();

    if (error || !lesson) {
      throw new BadRequestException('Lesson not found');
    }

    if (!lesson.r2_storage_key) {
      throw new BadRequestException('Lesson has no R2 media attached');
    }

    // 2. Verify enrollment if not free preview
    if (!lesson.is_preview) {
      const { data: enrollment } = await this.supabase
        .from('mentorship_enrollments')
        .select('id')
        .eq('student_id', userId)
        .eq('program_id', lesson.program_id)
        .eq('status', 'active')
        .maybeSingle();

      const { data: mentor } = await this.supabase
        .from('mentorship_programs')
        .select('id')
        .eq('id', lesson.program_id)
        .eq('mentor_id', userId)
        .maybeSingle();

      if (!enrollment && !mentor) {
        throw new ForbiddenException('User is not enrolled in this mentorship program');
      }
    }

    // 3. Generate presigned read URL from Cloudflare R2
    const playbackUrl = await this.storageService.getPresignedReadUrl(lesson.r2_storage_key);

    return {
      playbackUrl,
      contentType: lesson.content_type,
    };
  }
}
