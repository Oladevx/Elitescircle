import { Injectable, ServiceUnavailableException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';

@Injectable()
export class PerformanceService {
  private supabase: SupabaseClient;
  private mentorDirectoryCache: { data: any[]; cachedAt: number } | null = null;
  private cacheTTLMs = 60000; // 60 seconds TTL

  constructor(private readonly configService: ConfigService) {
    this.supabase = createClient(
      this.configService.get<string>('SUPABASE_URL', ''),
      this.configService.get<string>('SUPABASE_SERVICE_ROLE_KEY', ''),
    );
  }

  async getPerformanceBenchmarks() {
    // Composite indexes actually present in the DB (migration 00051).
    const { count, error } = await this.supabase
      .from('pg_indexes')
      .select('*', { count: 'exact', head: true })
      .eq('schemaname', 'public');

    return {
      auditPass: null,
      n1QueriesEliminated: 0,
      compositeIndexesCreated: error ? 0 : (count ?? 0),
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

    const { data, error } = await this.supabase
      .from('profiles')
      .select('id, full_name, email, avatar_url')
      .eq('active_role', 'mentor')
      .limit(200);

    if (error) {
      throw new ServiceUnavailableException(`Could not load mentor directory: ${error.message}`);
    }

    const freshData = data || [];
    this.mentorDirectoryCache = { data: freshData, cachedAt: now };

    return {
      fromCache: false,
      ttlRemainingSeconds: 60,
      mentors: freshData,
    };
  }
}
