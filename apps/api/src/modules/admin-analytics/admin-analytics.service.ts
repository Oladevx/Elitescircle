import { ForbiddenException, Injectable, ServiceUnavailableException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';

@Injectable()
export class AdminAnalyticsService {
  private supabase: SupabaseClient;

  constructor(private readonly configService: ConfigService) {
    this.supabase = createClient(
      this.configService.get<string>('SUPABASE_URL', ''),
      this.configService.get<string>('SUPABASE_SERVICE_ROLE_KEY', ''),
    );
  }

  private async count(table: string, filters: Record<string, string> = {}): Promise<number> {
    let query = this.supabase
      .from(table)
      .select('*', { count: 'exact', head: true });
    for (const [col, value] of Object.entries(filters)) {
      query = query.eq(col, value);
    }
    const { count, error } = await query;
    if (error) {
      throw new ServiceUnavailableException(`Rollup query failed on ${table}: ${error.message}`);
    }
    return count ?? 0;
  }

  private platformFeeRate(): number {
    const raw = this.configService.get<string>('PLATFORM_FEE_PERCENT', '10');
    const parsed = Number(raw);
    if (!Number.isFinite(parsed) || parsed < 0 || parsed > 100) return 0.1;
    return parsed / 100;
  }

  private async grossRevenueCents(): Promise<number> {
    const { data, error } = await this.supabase
      .from('payments')
      .select('amount_cents')
      .eq('status', 'succeeded');

    if (error) {
      throw new ServiceUnavailableException(`Revenue rollup failed: ${error.message}`);
    }
    return ((data || []) as { amount_cents: number }[]).reduce(
      (sum, p) => sum + (p.amount_cents ?? 0),
      0,
    );
  }

  private async verificationQueuePending(): Promise<number> {
    const { count, error } = await this.supabase
      .from('mentor_profiles')
      .select('*', { count: 'exact', head: true })
      .eq('verification_status', 'pending');
    return error ? 0 : (count ?? 0);
  }

  private async verificationThroughputApproved(): Promise<number> {
    const { count, error } = await this.supabase
      .from('mentor_profiles')
      .select('*', { count: 'exact', head: true })
      .eq('verification_status', 'approved');
    return error ? 0 : (count ?? 0);
  }

  private async buildRollup() {
    const [
      totalUsers,
      totalMentors,
      totalStudents,
      gross,
      pendingVerifications,
      approvedVerifications,
    ] = await Promise.all([
      this.count('profiles'),
      this.count('profiles', { active_role: 'mentor' }),
      this.count('profiles', { active_role: 'student' }),
      this.grossRevenueCents(),
      this.verificationQueuePending(),
      this.verificationThroughputApproved(),
    ]);

    const platformNetFeeCents = Math.round(gross * this.platformFeeRate());

    return {
      rollupDate: new Date().toISOString().split('T')[0],
      totalUsers,
      totalMentors,
      totalStudents,
      platformGrossRevenueCents: gross,
      platformNetFeeCents,
      verificationQueuePending: pendingVerifications,
      verificationThroughputApproved: approvedVerifications,
      growthRatePercent: null,
      monthlyRevenueTrend: [],
      lastComputedAt: new Date().toISOString(),
    };
  }

  private async audit(actorId: string, action: string) {
    await this.supabase.from('audit_logs').insert({
      actor_id: actorId,
      action,
      target_type: 'platform_analytics_rollups',
      target_id: 'system',
    });
  }

  async getPlatformAnalytics(requestingUserId: string, requestingUserRole: string) {
    if (requestingUserRole !== 'admin') {
      throw new ForbiddenException('Access denied: Platform Analytics dashboard is restricted to platform operators.');
    }

    const rollup = await this.buildRollup();
    await this.audit(requestingUserId, 'FETCH_ADMIN_PLATFORM_ANALYTICS_ROLLUP');
    return rollup;
  }

  async runPlatformRollup(requestingUserId: string, requestingUserRole: string) {
    if (requestingUserRole !== 'admin') {
      throw new ForbiddenException('Access denied: Only platform operators can execute platform rollups.');
    }

    const rollup = await this.buildRollup();
    await this.audit(requestingUserId, 'EXECUTE_PLATFORM_ANALYTICS_ROLLUP_JOB');
    return rollup;
  }
}
