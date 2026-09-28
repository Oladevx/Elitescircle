import { Injectable, ServiceUnavailableException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';

interface SecurityEventRow {
  id: string;
  event_type: string;
  user_id: string | null;
  ip_address: string;
  request_path: string;
  severity: string;
  details: Record<string, any>;
  created_at: string;
}

@Injectable()
export class SecurityService {
  private supabase: SupabaseClient;

  constructor(private readonly configService: ConfigService) {
    this.supabase = createClient(
      this.configService.get<string>('SUPABASE_URL', ''),
      this.configService.get<string>('SUPABASE_SERVICE_ROLE_KEY', ''),
    );
  }

  async getSecurityHealth() {
    const { count, error } = await this.supabase
      .from('security_audit_events')
      .select('*', { count: 'exact', head: true });

    if (error) {
      throw new ServiceUnavailableException(`Could not read security events: ${error.message}`);
    }

    return {
      status: 'MONITORING',
      rbacGuardCoverage: null,
      globalValidationPipe: null,
      securityEventsCount: count ?? 0,
      auditTimestamp: new Date().toISOString(),
    };
  }

  async getSecurityEvents() {
    const { data, error } = await this.supabase
      .from('security_audit_events')
      .select('*')
      .order('created_at', { ascending: false })
      .limit(200);

    if (error) {
      throw new ServiceUnavailableException(`Could not load security events: ${error.message}`);
    }

    return ((data || []) as SecurityEventRow[]).map((e) => ({
      id: e.id,
      eventType: e.event_type,
      userId: e.user_id,
      ipAddress: e.ip_address,
      requestPath: e.request_path,
      severity: e.severity,
      details: e.details,
      createdAt: e.created_at,
    }));
  }

  async logSecurityEvent(
    eventType: string,
    requestPath: string,
    severity: string = 'warning',
    details: Record<string, any> = {},
    userId?: string,
    ip?: string,
  ) {
    const { data, error } = await this.supabase
      .from('security_audit_events')
      .insert({
        event_type: eventType,
        user_id: userId || null,
        ip_address: ip || (details as any)?.ip || 'unknown',
        request_path: requestPath,
        severity,
        details,
      })
      .select('*')
      .single();

    if (error) {
      throw new ServiceUnavailableException(`Could not log security event: ${error.message}`);
    }

    const e = data as SecurityEventRow;
    return {
      id: e.id,
      eventType: e.event_type,
      userId: e.user_id,
      ipAddress: e.ip_address,
      requestPath: e.request_path,
      severity: e.severity,
      details: e.details,
      createdAt: e.created_at,
    };
  }
}
