import {
  Injectable,
  Logger,
  BadRequestException,
  ConflictException,
  ForbiddenException,
  NotFoundException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';
import { CreateEnrollmentDto } from './dto/create-enrollment.dto';

@Injectable()
export class EnrollmentsService {
  private readonly logger = new Logger(EnrollmentsService.name);
  private supabase: SupabaseClient;

  constructor(private readonly configService: ConfigService) {
    const supabaseUrl = this.configService.get<string>('SUPABASE_URL', '');
    const serviceRoleKey = this.configService.get<string>(
      'SUPABASE_SERVICE_ROLE_KEY',
      '',
    );
    this.supabase = createClient(supabaseUrl, serviceRoleKey);
  }

  /**
   * Atomic Student Enrollment (Loop 12)
   * Calls stored procedure `enroll_student_atomic` enforcing row lock (FOR UPDATE).
   */
  async enrollStudent(
    studentId: string,
    dto: CreateEnrollmentDto,
  ): Promise<any> {
    // Execute atomic RPC procedure
    const { data, error } = await this.supabase.rpc('enroll_student_atomic', {
      p_program_id: dto.programId,
      p_student_id: studentId,
      p_is_free: dto.isFree ?? false,
      p_cohort_id: dto.cohortId || null,
    });

    if (error) {
      if (error.message.includes('COHORT_FULL')) {
        throw new ConflictException(
          'Cohort capacity reached! This program is now full.',
        );
      }
      if (error.message.includes('ALREADY_ENROLLED')) {
        throw new ConflictException(
          'You are already enrolled in this program.',
        );
      }
      if (error.message.includes('PROGRAM_CLOSED')) {
        throw new BadRequestException('This program is closed to new enrollments.');
      }
      throw new BadRequestException(`Enrollment failed: ${error.message}`);
    }

    this.logger.log(
      `Student ${studentId} successfully enrolled in program ${dto.programId} (Status: ${data?.status})`,
    );

    return data;
  }

  async getMyEnrollments(studentId: string): Promise<any[]> {
    const { data, error } = await this.supabase
      .from('enrollments')
      .select('*, programs(*, mentor_profiles(*, profiles(*))), cohort_schedules(*)')
      .eq('student_id', studentId)
      .order('enrolled_at', { ascending: false });

    if (error) {
      throw new BadRequestException(`Failed to fetch enrollments: ${error.message}`);
    }

    return data || [];
  }

  async getProgramRoster(
    mentorId: string,
    programId: string,
  ): Promise<any[]> {
    // Verify program ownership
    const { data: program } = await this.supabase
      .from('programs')
      .select('mentor_id')
      .eq('id', programId)
      .single();

    if (!program || program.mentor_id !== mentorId) {
      throw new ForbiddenException('Permission denied.');
    }

    const { data, error } = await this.supabase
      .from('enrollments')
      .select('*, profiles:student_id(*), cohort_schedules(*)')
      .eq('program_id', programId)
      .order('enrolled_at', { ascending: false });

    if (error) {
      throw new BadRequestException(`Failed to fetch program roster: ${error.message}`);
    }

    return data || [];
  }
}
