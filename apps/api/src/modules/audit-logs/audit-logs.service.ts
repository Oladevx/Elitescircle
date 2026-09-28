import { ForbiddenException, Injectable, ServiceUnavailableException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';
import { GetAuditLogsDto } from './dto/get-audit-logs.dto';

interface AuditLogRow {
  id: string;
  actor_id: string;
  actor_role: string;
  action: string;
  target_type: string;
  target_id: string;
  metadata: Record<string, any>;
  ip_address: string;
  created_at: string;
}

@Injectable()
export class AuditLogsService {
  private supabase: SupabaseClient;

  constructor(private readonly configService: ConfigService) {
    this.supabase = createClient(
      this.configService.get<string>('SUPABASE_URL', ''),
      this.configService.get<string>('SUPABASE_SERVICE_ROLE_KEY', ''),
    );
  }

  async getAuditLogs(requestingUserId: string, requestingUserRole: string, dto: GetAuditLogsDto) {
    if (requestingUserRole !== 'admin') {
      throw new ForbiddenException('Access denied: Audit log viewer is restricted exclusively to platform administrators.');
    }

    let query = this.supabase
      .from('audit_logs')
      .select('*', { count: 'exact' })
      .order('created_at', { ascending: false })
      .limit(500);

    if (dto.action) {
      query = query.ilike('action', `%${dto.action}%`);
    }
    if (dto.targetType) {
      query = query.ilike('target_type', `%${dto.targetType}%`);
    }
    if (dto.actorId) {
      query = query.eq('actor_id', dto.actorId);
    }

    const { data, error, count } = await query;

    if (error) {
      throw new ServiceUnavailableException(`Could not load audit logs: ${error.message}`);
    }

    const logs = ((data || []) as AuditLogRow[]).map((l) => ({
      id: l.id,
      actorId: l.actor_id,
      actorRole: l.actor_role,
      action: l.action,
      targetType: l.target_type,
      targetId: l.target_id,
      metadata: l.metadata,
      ipAddress: l.ip_address,
      createdAt: l.created_at,
    }));

    return {
      totalCount: count ?? logs.length,
      logs,
    };
  }

  async logAction(
    actorId: string,
    actorRole: string,
    action: string,
    targetType: string,
    targetId: string,
    metadata: Record<string, any> = {},
    ip?: string,
  ) {
    const { data, error } = await this.supabase
      .from('audit_logs')
      .insert({
        actor_id: actorId,
        actor_role: actorRole,
        action,
        target_type: targetType,
        target_id: targetId,
        metadata,
        ip_address: ip || (metadata as any)?.ip || 'unknown',
      })
      .select('*')
      .single();

    if (error) {
      throw new ServiceUnavailableException(`Could not write audit log: ${error.message}`);
    }

    const l = data as AuditLogRow;
    return {
      id: l.id,
      actorId: l.actor_id,
      actorRole: l.actor_role,
      action: l.action,
      targetType: l.target_type,
      targetId: l.target_id,
      metadata: l.metadata,
      ipAddress: l.ip_address,
      createdAt: l.created_at,
    };
  }
}
