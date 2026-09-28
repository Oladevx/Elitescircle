import {
  Injectable,
  Logger,
  BadRequestException,
  ForbiddenException,
  NotFoundException,
  ConflictException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';
import { CreateProgramDto, UpdateProgramDto, ProgramTypeEnum } from './dto/create-program.dto';
import { CreateCohortScheduleDto, UpdateCohortScheduleDto } from './dto/create-cohort-schedule.dto';
import { MentorSubscriptionsService } from '../mentor-subscriptions/mentor-subscriptions.service';

@Injectable()
export class ProgramsService {
  private readonly logger = new Logger(ProgramsService.name);
  private supabase: SupabaseClient;

  constructor(
    private readonly configService: ConfigService,
    private readonly subscriptionsService: MentorSubscriptionsService,
  ) {
    const supabaseUrl = this.configService.get<string>('SUPABASE_URL', '');
    const serviceRoleKey = this.configService.get<string>(
      'SUPABASE_SERVICE_ROLE_KEY',
      '',
    );
    this.supabase = createClient(supabaseUrl, serviceRoleKey);
  }

  async createProgram(
    mentorId: string,
    dto: CreateProgramDto,
  ): Promise<any> {
    if (dto.type === ProgramTypeEnum.COHORT && (!dto.maxStudents || dto.maxStudents <= 0)) {
      throw new BadRequestException('Max students capacity is required for cohort programs.');
    }

    const programLimit = await this.subscriptionsService.canCreateProgram(mentorId);
    if (!programLimit.allowed) {
      throw new BadRequestException(
        `Your ${programLimit.tier} plan allows ${programLimit.limit} published program(s). Upgrade to publish more.`,
      );
    }

    const slug = `${dto.title.toLowerCase().replace(/[^a-z0-9]+/g, '-')}-${Date.now().toString(36)}`;

    const { data, error } = await this.supabase
      .from('programs')
      .insert({
        mentor_id: mentorId,
        title: dto.title,
        description: dto.description,
        type: dto.type,
        price_cents: dto.priceCents,
        currency: dto.currency || this.configService.get<string>('DEFAULT_CURRENCY', 'USD') || 'USD',
        max_students: dto.maxStudents || null,
        duration_days: dto.durationDays || null,
        slug: slug,
        status: 'draft',
      })
      .select()
      .single();

    if (error) {
      throw new BadRequestException(`Failed to create program: ${error.message}`);
    }

    this.logger.log(`Mentor ${mentorId} created draft program ${data.id}`);
    return data;
  }

  async updateProgram(
    mentorId: string,
    programId: string,
    dto: UpdateProgramDto,
  ): Promise<any> {
    // Verify program ownership
    const { data: program } = await this.supabase
      .from('programs')
      .select('*')
      .eq('id', programId)
      .single();

    if (!program) {
      throw new NotFoundException('Program not found.');
    }

    if (program.mentor_id !== mentorId) {
      throw new ForbiddenException('You do not have permission to edit this program.');
    }

    const updateData: any = {};
    if (dto.title !== undefined) updateData.title = dto.title;
    if (dto.description !== undefined) updateData.description = dto.description;
    if (dto.priceCents !== undefined) updateData.price_cents = dto.priceCents;
    if (dto.maxStudents !== undefined) updateData.max_students = dto.maxStudents;
    if (dto.durationDays !== undefined) updateData.duration_days = dto.durationDays;

    const { data, error } = await this.supabase
      .from('programs')
      .update(updateData)
      .eq('id', programId)
      .select()
      .single();

    if (error) {
      throw new BadRequestException(`Failed to update program: ${error.message}`);
    }

    return data;
  }

  async publishProgram(
    mentorId: string,
    programId: string,
  ): Promise<{ success: boolean; data: any }> {
    const { data: program } = await this.supabase
      .from('programs')
      .select('*')
      .eq('id', programId)
      .single();

    if (!program) {
      throw new NotFoundException('Program not found.');
    }

    if (program.mentor_id !== mentorId) {
      throw new ForbiddenException('You do not have permission to publish this program.');
    }

    // Gating check: Paid programs require verified mentor
    if (program.price_cents > 0) {
      const { data: mentor } = await this.supabase
        .from('mentor_profiles')
        .select('verification_status')
        .eq('user_id', mentorId)
        .single();

      if (!mentor || !['verified', 'approved'].includes(String(mentor.verification_status).toLowerCase())) {
        throw new ForbiddenException(
          'Unverified mentors cannot publish paid programs. Only verified mentors can publish paid programs.',
        );
      }
    }

    const { data, error } = await this.supabase
      .from('programs')
      .update({
        status: 'published',
        published_at: new Date().toISOString(),
      })
      .eq('id', programId)
      .select()
      .single();

    if (error) {
      throw new BadRequestException(`Failed to publish program: ${error.message}`);
    }

    this.logger.log(`Program ${programId} published by mentor ${mentorId}`);
    return { success: true, data };
  }

  async closeProgram(
    mentorId: string,
    programId: string,
  ): Promise<{ success: boolean; data: any }> {
    const { data: program } = await this.supabase
      .from('programs')
      .select('*')
      .eq('id', programId)
      .single();

    if (!program || program.mentor_id !== mentorId) {
      throw new ForbiddenException('Permission denied.');
    }

    const { data, error } = await this.supabase
      .from('programs')
      .update({ status: 'closed' })
      .eq('id', programId)
      .select()
      .single();

    if (error) {
      throw new BadRequestException(`Failed to close program: ${error.message}`);
    }

    return { success: true, data };
  }

  async archiveProgram(
    mentorId: string,
    programId: string,
  ): Promise<{ success: boolean; data: any }> {
    const { data: program } = await this.supabase
      .from('programs')
      .select('*')
      .eq('id', programId)
      .single();

    if (!program || program.mentor_id !== mentorId) {
      throw new ForbiddenException('Permission denied.');
    }

    // Protection rule: Check active enrollments before archiving
    const { data: activeEnrollments } = await this.supabase
      .from('enrollments')
      .select('id')
      .eq('program_id', programId)
      .eq('status', 'active');

    if (activeEnrollments && activeEnrollments.length > 0) {
      throw new ConflictException(
        'Cannot archive program while active student enrollments exist. Please close enrollment and complete active cohorts first.',
      );
    }

    const { data, error } = await this.supabase
      .from('programs')
      .update({ status: 'archived' })
      .eq('id', programId)
      .select()
      .single();

    if (error) {
      throw new BadRequestException(`Failed to archive program: ${error.message}`);
    }

    return { success: true, data };
  }

  async getMentorPrograms(mentorId: string, pagination?: { page?: number; limit?: number }): Promise<any[]> {
    const limit = Math.min(Math.max(Number(pagination?.limit) || 20, 1), 100);
    const page = Math.max(Number(pagination?.page) || 1, 1);
    const from = (page - 1) * limit;
    const { data, error } = await this.supabase
      .from('programs')
      .select('*, enrollments(count)')
      .eq('mentor_id', mentorId)
      .order('created_at', { ascending: false })
      .range(from, from + limit - 1);

    if (error) {
      throw new BadRequestException(`Failed to fetch mentor programs: ${error.message}`);
    }

    return data || [];
  }

  async getProgramById(programId: string): Promise<any> {
    const { data, error } = await this.supabase
      .from('programs')
      .select('*, mentor_profiles(*, profiles(*))')
      .eq('id', programId)
      .single();

    if (error || !data) {
      throw new NotFoundException('Program not found.');
    }

    return data;
  }

  // ── Cohort Scheduling Methods (Loop 11) ─────────────────────────────────

  async createCohortSchedule(
    mentorId: string,
    programId: string,
    dto: CreateCohortScheduleDto,
  ): Promise<any> {
    const { data: program } = await this.supabase
      .from('programs')
      .select('mentor_id')
      .eq('id', programId)
      .single();

    if (!program || program.mentor_id !== mentorId) {
      throw new ForbiddenException('Permission denied.');
    }

    // Compute end_date by adding durationWeeks to startDate
    const start = new Date(dto.startDate);
    const end = new Date(start);
    end.setDate(end.getDate() + dto.durationWeeks * 7);
    const endDateStr = end.toISOString().split('T')[0];

    const { data, error } = await this.supabase
      .from('cohort_schedules')
      .insert({
        program_id: programId,
        cohort_name: dto.cohortName,
        start_date: dto.startDate,
        end_date: endDateStr,
        meeting_day_of_week: dto.meetingDayOfWeek,
        meeting_start_time: dto.meetingStartTime,
        meeting_end_time: dto.meetingEndTime,
        timezone: dto.timezone,
        max_capacity: dto.maxCapacity,
      })
      .select()
      .single();

    if (error) {
      throw new BadRequestException(`Failed to create cohort schedule: ${error.message}`);
    }

    this.logger.log(`Mentor ${mentorId} created cohort schedule ${data.id} for program ${programId}`);
    return data;
  }

  async updateCohortSchedule(
    mentorId: string,
    cohortId: string,
    dto: UpdateCohortScheduleDto,
  ): Promise<any> {
    const { data: schedule } = await this.supabase
      .from('cohort_schedules')
      .select('*, programs(mentor_id)')
      .eq('id', cohortId)
      .single();

    if (!schedule || schedule.programs?.mentor_id !== mentorId) {
      throw new ForbiddenException('Permission denied.');
    }

    const updateData: any = {};
    if (dto.cohortName !== undefined) updateData.cohort_name = dto.cohortName;
    if (dto.meetingStartTime !== undefined) updateData.meeting_start_time = dto.meetingStartTime;
    if (dto.meetingEndTime !== undefined) updateData.meeting_end_time = dto.meetingEndTime;
    if (dto.meetingDayOfWeek !== undefined) updateData.meeting_day_of_week = dto.meetingDayOfWeek;
    if (dto.timezone !== undefined) updateData.timezone = dto.timezone;

    const { data, error } = await this.supabase
      .from('cohort_schedules')
      .update(updateData)
      .eq('id', cohortId)
      .select()
      .single();

    if (error) {
      throw new BadRequestException(`Failed to update cohort schedule: ${error.message}`);
    }

    // Check if active enrollments exist -> emit COHORT_SCHEDULE_CHANGED domain event
    const { data: activeEnrollments } = await this.supabase
      .from('enrollments')
      .select('student_id')
      .eq('program_id', schedule.program_id)
      .eq('status', 'active');

    if (activeEnrollments && activeEnrollments.length > 0) {
      const studentIds = activeEnrollments.map((e) => e.student_id);

      await this.supabase.from('domain_events').insert({
        event_type: 'COHORT_SCHEDULE_CHANGED',
        aggregate_type: 'cohort_schedules',
        aggregate_id: cohortId,
        payload: {
          programId: schedule.program_id,
          cohortName: data.cohort_name,
          oldSchedule: {
            dayOfWeek: schedule.meeting_day_of_week,
            startTime: schedule.meeting_start_time,
            endTime: schedule.meeting_end_time,
            timezone: schedule.timezone,
          },
          newSchedule: {
            dayOfWeek: data.meeting_day_of_week,
            startTime: data.meeting_start_time,
            endTime: data.meeting_end_time,
            timezone: data.timezone,
          },
          affectedStudentIds: studentIds,
        },
      });

      this.logger.log(
        `Emitted COHORT_SCHEDULE_CHANGED event for cohort ${cohortId} notifying ${studentIds.length} students.`,
      );
    }

    return data;
  }

  async getCohortSchedules(programId: string): Promise<any[]> {
    const { data, error } = await this.supabase
      .from('cohort_schedules')
      .select('*')
      .eq('program_id', programId)
      .order('start_date', { ascending: true });

    if (error) {
      throw new BadRequestException(`Failed to fetch cohort schedules: ${error.message}`);
    }

    return data || [];
  }
}
