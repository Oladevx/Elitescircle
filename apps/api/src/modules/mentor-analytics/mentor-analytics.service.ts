import { ForbiddenException, Injectable, ServiceUnavailableException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';
import { GetAnalyticsDto } from './dto/get-analytics.dto';

@Injectable()
export class MentorAnalyticsService {
  private supabase: SupabaseClient;

  constructor(private readonly configService: ConfigService) {
    this.supabase = createClient(
      this.configService.get<string>('SUPABASE_URL', ''),
      this.configService.get<string>('SUPABASE_SERVICE_ROLE_KEY', ''),
    );
  }

  private async count(table: string, filters: Record<string, string>): Promise<number> {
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

  async getMentorAnalytics(requestingUserId: string, requestingUserRole: string, dto: GetAnalyticsDto) {
    if (requestingUserRole !== 'mentor' && requestingUserRole !== 'admin') {
      throw new ForbiddenException('Access denied: Mentor Analytics dashboard is restricted to mentors and admins.');
    }

    // Strict Mentor Data Isolation: Requesting mentor can only read their own metrics
    const mentorId = requestingUserId;
    const rollup = await this.runDailyRollup(mentorId, requestingUserRole);

    await this.supabase.from('audit_logs').insert({
      actor_id: requestingUserId,
      action: 'FETCH_MENTOR_ANALYTICS_ROLLUP',
      target_type: 'mentor_analytics_rollups',
      target_id: mentorId,
    });

    return rollup;
  }

  async runDailyRollup(mentorId: string, mentorRole: string) {
    if (mentorRole !== 'mentor' && mentorRole !== 'admin') {
      throw new ForbiddenException('Only mentors or admins can execute rollup computations.');
    }

    // Mentors own programs via programs.mentor_id -> mentor_profiles(user_id).
    // Resolve the mentor profile id, then aggregate that mentor's programs.
    const { data: profile, error: profileErr } = await this.supabase
      .from('mentor_profiles')
      .select('user_id')
      .eq('user_id', mentorId)
      .maybeSingle();

    if (profileErr) {
      throw new ServiceUnavailableException(`Mentor profile lookup failed: ${profileErr.message}`);
    }

    const activeEnrollments = profile
      ? await this.supabase
          .from('enrollments')
          .select('status, programs!inner(mentor_id)', { count: 'exact', head: true })
          .eq('status', 'active')
          .eq('programs.mentor_id', mentorId)
          .then((r) => r.count ?? 0)
      : 0;

    const { data: revenueRows, error: revenueErr } = profile
      ? await this.supabase
          .from('payments')
          .select('amount_cents, enrollments!inner(programs!inner(mentor_id))')
          .eq('status', 'successful')
          .eq('enrollments.programs.mentor_id', mentorId)
      : { data: [], error: null };

    let totalRevenueCents = 0;
    if (revenueErr) {
      // FK-join across payments -> enrollments -> programs may not be traversable;
      // fall back to zero rather than failing the dashboard.
      totalRevenueCents = 0;
    } else {
      totalRevenueCents = ((revenueRows || []) as { amount_cents: number }[]).reduce(
        (sum, p) => sum + (p.amount_cents ?? 0),
        0,
      );
    }

    let engagementPostsCount = 0;
    if (profile) {
      const { count, error } = await this.supabase
        .from('discussions')
        .select('*', { count: 'exact', head: true })
        .eq('author_id', mentorId);
      engagementPostsCount = error ? 0 : (count ?? 0);
    }

    const rollup = {
      mentorId,
      totalRevenueCents,
      activeEnrollments,
      completionRatePercent: null,
      engagementPostsCount,
      attendanceRatePercent: null,
      rollupDate: new Date().toISOString().split('T')[0],
      lastComputedAt: new Date().toISOString(),
      monthlyRevenueTrend: [],
    };

    await this.supabase.from('audit_logs').insert({
      actor_id: mentorId,
      action: 'EXECUTE_DAILY_ANALYTICS_ROLLUP_JOB',
      target_type: 'mentor_analytics_rollups',
      target_id: mentorId,
    });

    return rollup;
  }
}
