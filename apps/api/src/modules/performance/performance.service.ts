import { Injectable } from '@nestjs/common';

@Injectable()
export class PerformanceService {
  private mentorDirectoryCache: { data: any[]; cachedAt: number } | null = null;
  private cacheTTLMs = 60000; // 60 seconds TTL

  async getPerformanceBenchmarks() {
    return {
      auditPass: null,
      n1QueriesEliminated: 0,
      compositeIndexesCreated: 0,
      benchmarks: [],
      timestamp: new Date().toISOString(),
    };
  }

  async getCachedMentorDirectory() {
    const now = Date.now();
    if (this.mentorDirectoryCache && now - this.mentorDirectoryCache.cachedAt < this.cacheTTLMs) {
      return {
        fromCache: true,
        ttlRemainingSeconds: Math.ceil((this.cacheTTLMs - (now - this.mentorDirectoryCache.cachedAt)) / 1000),
        mentors: this.mentorDirectoryCache.data,
      };
    }

    // Real mentor directory data must come from the database (not yet wired)
    const freshData: any[] = [];

    this.mentorDirectoryCache = { data: freshData, cachedAt: now };

    return {
      fromCache: false,
      ttlRemainingSeconds: 60,
      mentors: freshData,
    };
  }
}
