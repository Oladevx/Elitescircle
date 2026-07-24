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

@Injectable()
export class ProgramsService {
  private readonly logger = new Logger(ProgramsService.name);
  private supabase: SupabaseClient;

  constructor(private readonly configService: ConfigService) {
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

    const slug = `${dto.title.toLowerCase().replace(/[^a-z0-9]+/g, '-')}-${Date.now().toString(36)}`;

    const { data, error } = await this.supabase
      .from('programs')
      .insert({
        mentor_id: mentorId,
        title: dto.title,
        description: dto.description,
        type: dto.type,
        price_cents: dto.priceCents,
        currency: dto.currency || 'USD',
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

      if (!mentor || mentor.verification_status !== 'verified') {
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

  async getMentorPrograms(mentorId: string): Promise<any[]> {
    const { data, error } = await this.supabase
      .from('programs')
      .select('*, enrollments(count)')
      .eq('mentor_id', mentorId)
      .order('created_at', { ascending: false });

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
}
