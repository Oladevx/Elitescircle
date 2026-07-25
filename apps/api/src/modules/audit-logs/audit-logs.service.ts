import { ForbiddenException, Injectable } from '@nestjs/common';
import { GetAuditLogsDto } from './dto/get-audit-logs.dto';

@Injectable()
export class AuditLogsService {
  private auditLogs: any[] = [];

  constructor() {
    // Seed consolidated audit entries representing sensitive actions from Loops 9, 15, 17, 26, 27
    this.auditLogs.push(
      {
        id: 'audit-101',
        actorId: 'admin-1',
        actorRole: 'admin',
        action: 'APPROVE_MENTOR_KYC',
        targetType: 'mentor_verification_documents',
        targetId: 'doc-7788',
        metadata: { mentorId: 'mentor-1', reviewerId: 'admin-1', notes: 'Government ID & credentials verified.' },
        ipAddress: '192.168.1.100',
        createdAt: new Date(Date.now() - 3600000 * 24 * 3).toISOString(),
      },
      {
        id: 'audit-102',
        actorId: 'admin-1',
        actorRole: 'admin',
        action: 'INITIATE_MENTOR_PAYOUT',
        targetType: 'payouts',
        targetId: 'pay-501',
        metadata: { mentorId: 'mentor-1', amountCents: 450000, payoutMethod: 'stripe_connect' },
        ipAddress: '192.168.1.100',
        createdAt: new Date(Date.now() - 3600000 * 24 * 2).toISOString(),
      },
      {
        id: 'audit-103',
        actorId: 'admin-1',
        actorRole: 'admin',
        action: 'PROCESS_REFUND_TRANSACTION',
        targetType: 'payments',
        targetId: 'pay-202',
        metadata: { buyerId: 'stud-1', refundAmountCents: 9900, reason: 'Program cancellation within 24h refund window' },
        ipAddress: '192.168.1.100',
        createdAt: new Date(Date.now() - 3600000 * 18).toISOString(),
      },
      {
        id: 'audit-104',
        actorId: 'mentor-1',
        actorRole: 'mentor',
        action: 'DELETE_COMMUNITY_POST',
        targetType: 'discussions',
        targetId: 'disc-404',
        metadata: { programId: 'prog-1', deletionReason: 'Off-topic spam in community feed' },
        ipAddress: '192.168.1.105',
        createdAt: new Date(Date.now() - 3600000 * 6).toISOString(),
      },
      {
        id: 'audit-105',
        actorId: 'admin-1',
        actorRole: 'admin',
        action: 'DEANONYMIZE_PRAYER_REQUEST_ADMIN_ESCALATION',
        targetType: 'prayer_requests',
        targetId: 'pray-999',
        metadata: { requestId: 'pray-999', investigationReason: 'Safety threat investigation per Loop 27 policy' },
        ipAddress: '192.168.1.100',
        createdAt: new Date(Date.now() - 3600000 * 2).toISOString(),
      },
    );
  }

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
