import { ForbiddenException, Injectable } from '@nestjs/common';

@Injectable()
export class AdminAnalyticsService {
  private platformRollup: any;
  private auditLogs: any[] = [];

  constructor() {
    this.platformRollup = {
      rollupDate: new Date().toISOString().split('T')[0],
      totalUsers: 1420,
      totalMentors: 115,
      totalStudents: 1305,
      platformGrossRevenueCents: 16500000, // $165,000.00 gross
      platformNetFeeCents: 1650000, // $16,500.00 10% platform fee net
      verificationQueuePending: 4,
      verificationThroughputApproved: 111,
      growthRatePercent: 18.4,
      monthlyRevenueTrend: [
        { month: 'Jan', gross: 28000, netFee: 2800 },
        { month: 'Feb', gross: 39000, netFee: 3900 },
        { month: 'Mar', gross: 44000, netFee: 4400 },
        { month: 'Apr', gross: 54000, netFee: 5400 },
      ],
    };
  }

  async getPlatformAnalytics(requestingUserId: string, requestingUserRole: string) {
    if (requestingUserRole !== 'admin') {
      throw new ForbiddenException('Access denied: Platform Analytics dashboard is restricted to platform operators.');
    }

    this.auditLogs.push({
      id: `audit-${Date.now()}`,
      actorId: requestingUserId,
      action: 'FETCH_ADMIN_PLATFORM_ANALYTICS_ROLLUP',
      targetType: 'platform_analytics_rollups',
      targetId: 'system',
      createdAt: new Date().toISOString(),
    });

    return this.platformRollup;
  }

  async runPlatformRollup(requestingUserId: string, requestingUserRole: string) {
    if (requestingUserRole !== 'admin') {
      throw new ForbiddenException('Access denied: Only platform operators can execute platform rollups.');
    }

    this.platformRollup = {
      ...this.platformRollup,
      totalUsers: 1480,
      totalStudents: 1365,
      platformGrossRevenueCents: 17800000, // $178,000.00
      platformNetFeeCents: 1780000, // $17,800.00
      growthRatePercent: 21.2,
      lastComputedAt: new Date().toISOString(),
    };

    this.auditLogs.push({
      id: `audit-${Date.now()}`,
      actorId: requestingUserId,
      action: 'EXECUTE_PLATFORM_ANALYTICS_ROLLUP_JOB',
      targetType: 'platform_analytics_rollups',
      targetId: 'system',
      createdAt: new Date().toISOString(),
    });

    return this.platformRollup;
  }
}
