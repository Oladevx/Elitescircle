import { ForbiddenException, Injectable } from '@nestjs/common';
import { GetAuditLogsDto } from './dto/get-audit-logs.dto';

@Injectable()
export class AuditLogsService {
  private auditLogs: any[] = [];

  async getAuditLogs(requestingUserId: string, requestingUserRole: string, dto: GetAuditLogsDto) {
    if (requestingUserRole !== 'admin') {
      throw new ForbiddenException('Access denied: Audit log viewer is restricted exclusively to platform administrators.');
    }

    let logs = [...this.auditLogs];

    if (dto.action) {
      logs = logs.filter((l) => l.action.toLowerCase().includes(dto.action!.toLowerCase()));
    }
    if (dto.targetType) {
      logs = logs.filter((l) => l.targetType.toLowerCase().includes(dto.targetType!.toLowerCase()));
    }
    if (dto.actorId) {
      logs = logs.filter((l) => l.actorId === dto.actorId);
    }

    return {
      totalCount: logs.length,
      logs: logs.sort((a, b) => new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime()),
    };
  }

  async logAction(
    actorId: string,
    actorRole: string,
    action: string,
    targetType: string,
    targetId: string,
    metadata: Record<string, any> = {},
  ) {
    const entry = {
      id: `audit-${Date.now()}`,
      actorId,
      actorRole,
      action,
      targetType,
      targetId,
      metadata,
      ipAddress: '127.0.0.1',
      createdAt: new Date().toISOString(),
    };

    this.auditLogs.unshift(entry);
    return entry;
  }
}
