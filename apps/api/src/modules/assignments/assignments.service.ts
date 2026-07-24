import {
  Injectable,
  Logger,
  BadRequestException,
  NotFoundException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';
import { CreateAssignmentDto } from './dto/create-assignment.dto';
import { SubmitAssignmentDto } from './dto/submit-assignment.dto';
import { GradeSubmissionDto } from './dto/grade-submission.dto';

@Injectable()
export class AssignmentsService {
  private readonly logger = new Logger(AssignmentsService.name);
  private supabase: SupabaseClient;

  constructor(private readonly configService: ConfigService) {
    const supabaseUrl = this.configService.get<string>('SUPABASE_URL', '');
    const serviceRoleKey = this.configService.get<string>(
      'SUPABASE_SERVICE_ROLE_KEY',
      '',
    );
    this.supabase = createClient(supabaseUrl, serviceRoleKey);
  }

  async createAssignment(dto: CreateAssignmentDto): Promise<any> {
    const { data, error } = await this.supabase
      .from('assignments')
      .insert({
        lesson_id: dto.lessonId,
        prompt: dto.prompt,
        submission_type: dto.submissionType || 'text',
        max_score: dto.maxScore || 100,
        due_at: dto.dueAt || null,
      })
      .select()
      .single();

    if (error) {
      throw new BadRequestException(`Failed to create assignment: ${error.message}`);
    }

    this.logger.log(`Created assignment ${data.id} for lesson ${dto.lessonId}`);
    return data;
  }

  async getLessonAssignments(lessonId: string): Promise<any[]> {
    const { data, error } = await this.supabase
      .from('assignments')
      .select('*')
      .eq('lesson_id', lessonId);

    if (error) {
      throw new BadRequestException(`Failed to fetch assignments: ${error.message}`);
    }

    return data || [];
  }

  async submitAssignment(studentId: string, dto: SubmitAssignmentDto): Promise<any> {
    if (!dto.textContent && !dto.fileAssetId) {
      throw new BadRequestException('Assignment submission must contain text content or an uploaded file asset');
    }

    // Determine current highest version for this student & assignment
    const { data: existingSubmissions } = await this.supabase
      .from('submissions')
      .select('version')
      .eq('assignment_id', dto.assignmentId)
      .eq('student_id', studentId)
      .order('version', { ascending: false })
      .limit(1);

    const nextVersion = existingSubmissions && existingSubmissions.length > 0 ? existingSubmissions[0].version + 1 : 1;

    // Create new versioned submission (preserves prior submission history & feedback)
    const { data: submission, error } = await this.supabase
      .from('submissions')
      .insert({
        assignment_id: dto.assignmentId,
        student_id: studentId,
        version: nextVersion,
        text_content: dto.textContent || null,
        file_asset_id: dto.fileAssetId || null,
        status: 'submitted',
      })
      .select()
      .single();

    if (error) {
      throw new BadRequestException(`Failed to submit assignment: ${error.message}`);
    }

    // Emit domain event for notification triggers (ASSIGNMENT_SUBMITTED)
    await this.supabase.from('domain_events').insert({
      event_type: 'ASSIGNMENT_SUBMITTED',
      aggregate_id: dto.assignmentId,
      payload: {
        submissionId: submission.id,
        studentId,
        version: nextVersion,
      },
    });

    this.logger.log(`Student ${studentId} submitted version ${nextVersion} for assignment ${dto.assignmentId}`);
    return submission;
  }

  async getStudentSubmissions(studentId: string, assignmentId: string): Promise<any[]> {
    const { data, error } = await this.supabase
      .from('submissions')
      .select('*, media_assets(*)')
      .eq('assignment_id', assignmentId)
      .eq('student_id', studentId)
      .order('version', { ascending: false });

    if (error) {
      throw new BadRequestException(`Failed to fetch student submissions: ${error.message}`);
    }

    return data || [];
  }

  async getAssignmentSubmissionsRoster(assignmentId: string): Promise<any[]> {
    const { data, error } = await this.supabase
      .from('submissions')
      .select('*, users!student_id(email), media_assets(*)')
      .eq('assignment_id', assignmentId)
      .order('created_at', { ascending: false });

    if (error) {
      throw new BadRequestException(`Failed to fetch assignment roster: ${error.message}`);
    }

    return data || [];
  }

  async gradeSubmission(mentorId: string, dto: GradeSubmissionDto): Promise<any> {
    const { data: submission, error: fetchError } = await this.supabase
      .from('submissions')
      .select('*, assignments(max_score)')
      .eq('id', dto.submissionId)
      .single();

    if (fetchError || !submission) {
      throw new NotFoundException('Submission not found');
    }

    const maxScore = submission.assignments?.max_score || 100;
    if (dto.score > maxScore) {
      throw new BadRequestException(`Score cannot exceed maximum assignment score of ${maxScore}`);
    }

    const { data: updatedSubmission, error: updateError } = await this.supabase
      .from('submissions')
      .update({
        score: dto.score,
        feedback: dto.feedback,
        status: dto.status || 'graded',
        graded_at: new Date().toISOString(),
        updated_at: new Date().toISOString(),
      })
      .eq('id', dto.submissionId)
      .select()
      .single();

    if (updateError) {
      throw new BadRequestException(`Failed to grade submission: ${updateError.message}`);
    }

    // Emit domain event for notification triggers (ASSIGNMENT_GRADED)
    await this.supabase.from('domain_events').insert({
      event_type: 'ASSIGNMENT_GRADED',
      aggregate_id: updatedSubmission.id,
      payload: {
        studentId: updatedSubmission.student_id,
        score: dto.score,
        status: updatedSubmission.status,
      },
    });

    this.logger.log(`Mentor ${mentorId} graded submission ${dto.submissionId} with score ${dto.score}/${maxScore}`);
    return updatedSubmission;
  }
}
