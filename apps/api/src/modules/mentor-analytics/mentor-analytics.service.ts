import { ForbiddenException, Injectable } from '@nestjs/common';
import { GetAnalyticsDto } from './dto/get-analytics.dto';

@Injectable()
export class MentorAnalyticsService {
  private rollupsMap: Map<string, any> = new Map();
  private auditLogs: any[] = [];

  async getMentorAnalytics(requestingUserId: string, requestingUserRole: string, dto: GetAnalyticsDto) {
    if (requestingUserRole !== 'mentor' && requestingUserRole !== 'admin') {
      throw new ForbiddenException('Access denied: Mentor Analytics dashboard is restricted to mentors and admins.');
    }

    // Strict Mentor Data Isolation: Requesting mentor can only read their own metrics
    const mentorId = requestingUserId;

    let rollup = this.rollupsMap.get(mentorId);
    if (!rollup) {
      rollup = await this.runDailyRollup(mentorId, requestingUserRole);
    }

    this.auditLogs.push({
      id: `audit-${Date.now()}`,
      actorId: requestingUserId,
      action: 'FETCH_MENTOR_ANALYTICS_ROLLUP',
      targetType: 'mentor_analytics_rollups',
      targetId: mentorId,
      createdAt: new Date().toISOString(),
    });

    return rollup;
  }

  async runDailyRollup(mentorId: string, mentorRole: string) {
    if (mentorRole !== 'mentor' && mentorRole !== 'admin') {
      throw new ForbiddenException('Only mentors or admins can execute rollup computations.');
    }

    const rollup = {
      mentorId,
      totalRevenueCents: 0,
      activeEnrollments: 0,
      completionRatePercent: 0,
      engagementPostsCount: 0,
      attendanceRatePercent: 0,
      rollupDate: new Date().toISOString().split('T')[0],
      lastComputedAt: new Date().toISOString(),
      monthlyRevenueTrend: [],
    };

    this.rollupsMap.set(mentorId, rollup);

    this.auditLogs.push({
      id: `audit-${Date.now()}`,
      actorId: mentorId,
      action: 'EXECUTE_DAILY_ANALYTICS_ROLLUP_JOB',
      targetType: 'mentor_analytics_rollups',
      targetId: mentorId,
      createdAt: new Date().toISOString(),
    });

    return rollup;
  }
}
