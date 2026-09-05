import {
  BadRequestException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';
import { CreateReportDto } from './dto/create-report.dto';
import { ResolveReportDto } from './dto/resolve-report.dto';

interface ReportRow {
  id: string;
  target_type: string;
  target_id: string;
  reporter_id: string;
  reason: string;
  status: string;
  created_at: string;
  resolved_at: string | null;
  resolved_by: string | null;
  resolution_notes: string | null;
}

@Injectable()
export class ModerationService {
  private supabase: SupabaseClient;

  constructor(private readonly configService: ConfigService) {
    const supabaseUrl = this.configService.get<string>('SUPABASE_URL', '');
    const serviceRoleKey = this.configService.get<string>(
      'SUPABASE_SERVICE_ROLE_KEY',
      '',
    );
    this.supabase = createClient(supabaseUrl, serviceRoleKey);
  }

  private mapReport(row: ReportRow) {
    return {
      id: row.id,
      targetType: row.target_type,
      targetId: row.target_id,
      reporterId: row.reporter_id,
      reason: row.reason,
      status: row.status,
      createdAt: row.created_at,
      resolvedAt: row.resolved_at,
      resolvedBy: row.resolved_by,
      resolutionNotes: row.resolution_notes ?? '',
    };
  }

  async createReport(reporterId: string, dto: CreateReportDto) {
    const { data, error } = await this.supabase
      .from('reports')
      .insert({
        target_type: dto.targetType,
        target_id: dto.targetId,
        reporter_id: reporterId,
        reason: dto.reason,
        status: 'pending',
      })
      .select('*')
      .single();

    if (error) {
      throw new BadRequestException(
        `Failed to submit report: ${error.message}`,
      );
    }

    return this.mapReport(data as ReportRow);
  }

  async moderatePost(
    actorId: string,
    actorRole: string,
    postId: string,
    action: 'pin' | 'unpin' | 'delete',
  ) {
    // Server-side Scoping Check: Mentors can only moderate their own program's posts
    const isMentor = actorRole === 'mentor';
    const isAdmin = actorRole === 'admin';

    if (!isMentor && !isAdmin) {
      throw new ForbiddenException('Unauthorized: Mentors or Admins only.');
    }

    // Atomic scoped moderation stored procedure (migration 00034)
    const { error } = await this.supabase.rpc('moderate_post_atomic', {
      p_post_id: postId,
      p_action: action,
      p_actor_id: actorId,
    });

    if (error) {
      if (error.message.includes('POST_NOT_FOUND')) {
        throw new NotFoundException('Discussion post not found.');
      }
      if (error.message.includes('UNAUTHORIZED_MODERATION')) {
        throw new ForbiddenException(
          'Mentors can only moderate posts in their own programs.',
        );
      }
      throw new BadRequestException(
        `Moderation action failed: ${error.message}`,
      );
    }

    return {
      postId,
      action,
      actorId,
      status: 'success',
      message: `Post ${action} completed successfully with audit trail.`,
    };
  }

  async getAdminReportQueue(userRole: string) {
    if (userRole !== 'admin') {
      throw new ForbiddenException('Access denied: Admin queue only.');
    }

    const { data, error } = await this.supabase
      .from('reports')
      .select('*')
      .order('created_at', { ascending: false });

    if (error) {
      throw new BadRequestException(
        `Failed to fetch report queue: ${error.message}`,
      );
    }

    return (data || []).map((row: ReportRow) => this.mapReport(row));
  }

  async resolveReport(
    adminId: string,
    userRole: string,
    reportId: string,
    dto: ResolveReportDto,
  ) {
    if (userRole !== 'admin') {
      throw new ForbiddenException('Access denied: Admin queue only.');
    }

    const { data: report, error: fetchError } = await this.supabase
      .from('reports')
      .select('*')
      .eq('id', reportId)
      .single();

    if (fetchError || !report) {
      throw new NotFoundException('Report not found.');
    }

    const resolvedAt = new Date().toISOString();

    const { data: updated, error: updateError } = await this.supabase
      .from('reports')
      .update({
        status: dto.status,
        resolved_at: resolvedAt,
        resolved_by: adminId,
        resolution_notes: dto.notes || '',
      })
      .eq('id', reportId)
      .select('*')
      .single();

    if (updateError || !updated) {
      throw new BadRequestException(
        `Failed to resolve report: ${updateError?.message ?? 'unknown error'}`,
      );
    }

    // Log resolution to audit_logs
    await this.supabase.from('audit_logs').insert({
      actor_id: adminId,
      action: `RESOLVE_REPORT_${dto.status.toUpperCase()}`,
      target_type: 'reports',
      target_id: reportId,
      metadata: {
        status: dto.status,
        deleteTargetContent: dto.deleteTargetContent ?? null,
      },
    });

    return this.mapReport(updated as ReportRow);
  }
}
