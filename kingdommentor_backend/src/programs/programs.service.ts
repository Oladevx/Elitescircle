import { Injectable, BadRequestException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';

@Injectable()
export class ProgramsService {
  private supabase: SupabaseClient;

  constructor(private configService: ConfigService) {
    const url = this.configService.get<string>('SUPABASE_URL') || 'https://placeholder.supabase.co';
    const serviceKey = this.configService.get<string>('SUPABASE_SERVICE_ROLE_KEY') || 'placeholder-service-key';
    this.supabase = createClient(url, serviceKey);
  }

  async validateProgramCapacity(programId: string): Promise<{ isAvailable: boolean; enrolledCount: number; maxStudents: number }> {
    const { data: program, error } = await this.supabase
      .from('mentorship_programs')
      .select('enrolled_count, max_students, status')
      .eq('id', programId)
      .maybeSingle();

    if (error || !program) {
      throw new BadRequestException('Program not found');
    }

    const isAvailable = program.status === 'published' && (program.max_students === 0 || program.enrolled_count < program.max_students);

    return {
      isAvailable,
      enrolledCount: program.enrolled_count,
      maxStudents: program.max_students,
    };
  }
}
