import { ForbiddenException, Injectable } from '@nestjs/common';
import { GetAnalyticsDto } from './dto/get-analytics.dto';

@Injectable()
export class MentorAnalyticsService {
  private rollupsMap: Map<string, any> = new Map();
  private auditLogs: any[] = [];

  constructor() {
    // Seed default demo rollup metrics for mentor-1
    this.rollupsMap.set('mentor-1', {
      mentorId: 'mentor-1',
      totalRevenueCents: 1485000, // $14,850.00
      activeEnrollments: 48,
      completionRatePercent: 87.5,
      engagementPostsCount: 142,
      attendanceRatePercent: 94.2,
      rollupDate: new Date().toISOString().split('T')[0],
      monthlyRevenueTrend: [
        { month: 'Jan', revenue: 2400 },
        { month: 'Feb', revenue: 3800 },
        { month: 'Mar', revenue: 4200 },
        { month: 'Apr', revenue: 4450 },
      ],
    });
  }

  async getMentorAnalytics(requestingUserId: string, requestingUserRole: string, dto: GetAnalyticsDto) {
    if (requestingUserRole !== 'mentor' && requestingUserRole !== 'admin') {
      throw new ForbiddenException('Access denied: Mentor Analytics dashboard is restricted to mentors and admins.');
    }

    // Strict Mentor Data Isolation: Requesting mentor can only read their own metrics
    const mentorId = requestingUserRole === 'admin' ? (dto.programId ? 'mentor-1' : requestingUserId) : requestingUserId;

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
      totalRevenueCents: 1590000, // $15,900.00
      activeEnrollments: 52,
      completionRatePercent: 91.0,
      engagementPostsCount: 168,
      attendanceRatePercent: 96.5,
      rollupDate: new Date().toISOString().split('T')[0],
      lastComputedAt: new Date().toISOString(),
      monthlyRevenueTrend: [
        { month: 'Jan', revenue: 2400 },
        { month: 'Feb', revenue: 3800 },
        { month: 'Mar', revenue: 4200 },
        { month: 'Apr', revenue: 5500 },
      ],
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
