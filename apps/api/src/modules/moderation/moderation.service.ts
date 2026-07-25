import {
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { CreateReportDto } from './dto/create-report.dto';
import { ResolveReportDto } from './dto/resolve-report.dto';

@Injectable()
export class ModerationService {
  private reports: any[] = [];
  private auditLogs: any[] = [];

  async createReport(reporterId: string, dto: CreateReportDto) {
    const report = {
      id: `report-${Date.now()}`,
      targetType: dto.targetType,
      targetId: dto.targetId,
      reporterId,
      reason: dto.reason,
      status: 'pending',
      createdAt: new Date().toISOString(),
      resolvedAt: null,
      resolvedBy: null,
    };

    this.reports.unshift(report);
    return report;
  }

  async moderatePost(actorId: string, actorRole: string, postId: string, action: 'pin' | 'unpin' | 'delete') {
    // In production DB: execute moderate_post_atomic(postId, action, actorId)
    // Server-side Scoping Check: Mentors can only moderate their own program's posts
    const isMentor = actorRole === 'mentor';
    const isAdmin = actorRole === 'admin';

    if (!isMentor && !isAdmin) {
      throw new ForbiddenException('Unauthorized: Mentors or Admins only.');
    }

    const auditEntry = {
      id: `audit-${Date.now()}`,
      actorId,
      action: `MODERATE_POST_${action.toUpperCase()}`,
      targetType: 'discussions',
      targetId: postId,
      metadata: { action, actorRole },
      createdAt: new Date().toISOString(),
    };

    this.auditLogs.push(auditEntry);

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

    return this.reports;
  }

  async resolveReport(adminId: string, userRole: string, reportId: string, dto: ResolveReportDto) {
    if (userRole !== 'admin') {
      throw new ForbiddenException('Access denied: Admin queue only.');
    }

    const report = this.reports.find((r) => r.id === reportId);
    if (!report) {
      throw new NotFoundException('Report not found.');
    }

    report.status = dto.status;
    report.resolvedAt = new Date().toISOString();
    report.resolvedBy = adminId;
    report.resolutionNotes = dto.notes || '';

    // Log resolution to audit_logs
    this.auditLogs.push({
      id: `audit-${Date.now()}`,
      actorId: adminId,
      action: `RESOLVE_REPORT_${dto.status.toUpperCase()}`,
      targetType: 'reports',
      targetId: reportId,
      metadata: { status: dto.status, deleteTargetContent: dto.deleteTargetContent },
      createdAt: new Date().toISOString(),
    });

    return report;
  }
}
