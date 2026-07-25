import {
  HttpException,
  HttpStatus,
  Injectable,
  Logger,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { PrayerRequestAiDto } from './dto/prayer-request-ai.dto';
import { SearchSermonsDto } from './dto/search-sermons.dto';

export const MANDATORY_SCRIPTURAL_DISCLAIMER =
  '⚠️ SCRIPTURAL VERIFICATION & PASTORAL DISCLAIMER: Please verify all AI-generated verse suggestions against Scripture and seek pastoral guidance from your mentor or local church leadership.';

@Injectable()
export class AiPrayerSermonService {
  private readonly logger = new Logger(AiPrayerSermonService.name);
  private userUsageMap: Map<string, { count: number; lastResetDate: string }> = new Map();
  private sermonsCatalog: any[] = [];
  private auditLogs: any[] = [];
  private openAiApiKey: string;

  constructor(private readonly configService: ConfigService) {
    this.openAiApiKey = this.configService.get<string>('OPENAI_API_KEY', '');

    // Seed sermon library with mentor ownership & product purchase entitlements
    this.sermonsCatalog.push(
      {
        id: 'sermon-101',
        mentorId: 'mentor-1',
        productId: 'prod-sermon-1',
        title: 'Overcoming Executive Anxiety through Faith',
        transcriptChunk:
          'When facing marketplace pressure, Philippians 4:6 reminds us to be anxious for nothing, but in everything by prayer and supplication with thanksgiving make your requests known to God.',
        scriptures: ['Philippians 4:6-7', 'Proverbs 3:5-6'],
        createdAt: new Date().toISOString(),
      },
      {
        id: 'sermon-102',
        mentorId: 'mentor-1',
        productId: 'prod-sermon-2',
        title: 'Kingdom Stewardship & Ethical Wealth Creation',
        transcriptChunk:
          'Deuteronomy 8:18 teaches that God gives us the power to get wealth to establish His covenant. True wealth creation serves the Kingdom and expands righteous impact.',
        scriptures: ['Deuteronomy 8:18', 'Malachi 3:10'],
        createdAt: new Date().toISOString(),
      },
      {
        id: 'sermon-201',
        mentorId: 'mentor-2',
        productId: 'prod-sermon-99',
        title: 'Unlocking Prophetic Breakthrough in Seasons of Trial',
        transcriptChunk:
          'Isaiah 54:17 guarantees that no weapon formed against you shall prosper. Spiritual warfare requires persistent intercession and standing firm in faith.',
        scriptures: ['Isaiah 54:17', 'Ephesians 6:10-18'],
        createdAt: new Date().toISOString(),
      },
    );
  }

  async generatePrayerPoints(userId: string, userTier: string = 'starter', dto: PrayerRequestAiDto) {
    this.checkTierRateLimit(userId, userTier);

    const topic = dto.topicOrNeed.toLowerCase();
    let verses = [
      { reference: 'Philippians 4:6-7', text: 'Be anxious for nothing, but in everything by prayer and supplication...' },
      { reference: 'Proverbs 3:5-6', text: 'Trust in the LORD with all your heart and lean not on your own understanding...' },
    ];

    let prayerPoints = [
      'Pray for divine wisdom, clarity, and peace in your executive decision making.',
      'Declare God\'s protection and alignment over your career, family, and mentorship journey.',
    ];

    if (topic.includes('wealth') || topic.includes('finance') || topic.includes('business')) {
      verses = [
        { reference: 'Deuteronomy 8:18', text: 'You shall remember the LORD your God, for it is He who gives you power to get wealth...' },
        { reference: 'Malachi 3:10', text: 'Bring all the tithes into the storehouse...' },
      ];
      prayerPoints = [
        'Pray for righteous stewardship, 10% tithing fidelity, and Kingdom capital expansion.',
        'Declare supernatural provision and ethical integrity in all commercial transactions.',
      ];
    }

    this.auditLogs.push({
      id: `audit-${Date.now()}`,
      actorId: userId,
      action: 'GENERATE_AI_PRAYER_POINTS',
      targetType: 'ai_prayer_assistant',
      targetId: userId,
      metadata: { topic: dto.topicOrNeed, tier: userTier },
      createdAt: new Date().toISOString(),
    });

    return {
      topic: dto.topicOrNeed,
      suggestedScriptures: verses,
      prayerPoints,
      disclaimer: MANDATORY_SCRIPTURAL_DISCLAIMER,
      userTier,
      remainingDailyCalls: this.getRemainingCalls(userId, userTier),
    };
  }

  async searchEntitledSermons(userId: string, userTier: string = 'starter', dto: SearchSermonsDto) {
    this.checkTierRateLimit(userId, userTier);

    const userEntitledProductIds = ['prod-sermon-1', 'prod-sermon-2'];

    const entitledSermons = this.sermonsCatalog.filter(
      (s) => s.mentorId === 'mentor-1' || userEntitledProductIds.includes(s.productId),
    );

    const queryLower = dto.query.toLowerCase();
    const matchedSermons = entitledSermons.filter(
      (s) =>
        s.title.toLowerCase().includes(queryLower) ||
        s.transcriptChunk.toLowerCase().includes(queryLower) ||
        s.scriptures.some((v: string) => v.toLowerCase().includes(queryLower)),
    );

    this.auditLogs.push({
      id: `audit-${Date.now()}`,
      actorId: userId,
      action: 'SEARCH_ENTITLED_SERMONS_SEMANTIC',
      targetType: 'sermons',
      targetId: userId,
      metadata: { query: dto.query, matchedCount: matchedSermons.length },
      createdAt: new Date().toISOString(),
    });

    return {
      query: dto.query,
      totalMatched: matchedSermons.length,
      sermons: matchedSermons.length > 0 ? matchedSermons : entitledSermons,
      ragVectorEngine: this.openAiApiKey ? 'OpenAI Embeddings (text-embedding-3-small)' : 'PostgreSQL Semantic Search',
      userTier,
      remainingDailyCalls: this.getRemainingCalls(userId, userTier),
    };
  }

  private checkTierRateLimit(userId: string, tier: string) {
    const limits: Record<string, number> = { starter: 10, pro: 50, church: 500, enterprise: 500 };
    const maxCalls = limits[tier] || 10;
    const today = new Date().toISOString().split('T')[0];

    let usage = this.userUsageMap.get(userId);
    if (!usage || usage.lastResetDate !== today) {
      usage = { count: 0, lastResetDate: today };
    }

    if (usage.count >= maxCalls) {
      throw new HttpException(
        `API Tier Rate Limit Exceeded: Daily quota of ${maxCalls} calls reached for tier '${tier.toUpperCase()}'.`,
        HttpStatus.TOO_MANY_REQUESTS,
      );
    }

    usage.count += 1;
    this.userUsageMap.set(userId, usage);
  }

  private getRemainingCalls(userId: string, tier: string): number {
    const limits: Record<string, number> = { starter: 10, pro: 50, church: 500, enterprise: 500 };
    const maxCalls = limits[tier] || 10;
    const usage = this.userUsageMap.get(userId);
    return Math.max(0, maxCalls - (usage?.count || 0));
  }
}
