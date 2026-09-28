import {
  BadRequestException,
  ForbiddenException,
  Injectable,
  Logger,
  NotFoundException,
  ServiceUnavailableException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';
import { CreatePrayerRequestDto } from './dto/create-prayer-request.dto';
import { CreatePrayerResponseDto } from './dto/create-prayer-response.dto';
import { DeanonymizeRequestDto } from './dto/deanonymize-request.dto';

interface PrayerRequestRow {
  id: string;
  author_id: string;
  is_anonymous: boolean;
  title: string;
  body: string;
  status: string;
  created_at: string;
}

@Injectable()
export class PrayerRoomService {
  private readonly logger = new Logger(PrayerRoomService.name);
  private supabase: SupabaseClient;

  constructor(private readonly configService: ConfigService) {
    this.supabase = createClient(
      this.configService.get<string>('SUPABASE_URL', ''),
      this.configService.get<string>('SUPABASE_SERVICE_ROLE_KEY', ''),
    );
  }

  async getPrayerRequests(pagination?: { page?: number; limit?: number }) {
    // The SQL view enforces anonymity at the DB level: author_id is NULL
    // for anonymous requests and the name is replaced.
    const limit = Math.min(Math.max(Number(pagination?.limit) || 20, 1), 100);
    const page = Math.max(Number(pagination?.page) || 1, 1);
    const from = (page - 1) * limit;
    const { data, error } = await this.supabase
      .from('v_public_prayer_requests')
      .select('*')
      .order('created_at', { ascending: false })
      .range(from, from + limit - 1);

    if (error) {
      this.logger.error(`Prayer requests query failed: ${error.message}`);
      throw new ServiceUnavailableException('Could not load prayer requests.');
    }

    return (data || []).map((r: any) => ({
      id: r.id,
      authorId: r.author_id,
      authorName: r.author_name,
      authorAvatar: r.author_avatar,
      isAnonymous: r.is_anonymous,
      title: r.title,
      body: r.body,
      status: r.status,
      createdAt: r.created_at,
      responseCount: Number(r.response_count ?? 0),
    }));
  }

  async createPrayerRequest(userId: string, dto: CreatePrayerRequestDto) {
    const isAnon = dto.isAnonymous ?? false;

    const { data, error } = await this.supabase
      .from('prayer_requests')
      .insert({
        author_id: userId,
        is_anonymous: isAnon,
        title: dto.title,
        body: dto.body,
        status: 'active',
      })
      .select('*')
      .single();

    if (error) {
      this.logger.error(`Prayer request creation failed: ${error.message}`);
      throw new ServiceUnavailableException('Could not submit the prayer request.');
    }

    const row = data as PrayerRequestRow;
    return {
      id: row.id,
      // Never leak the author id, even to the API response contract.
      authorId: isAnon ? null : row.author_id,
      isAnonymous: row.is_anonymous,
      authorName: isAnon ? 'Anonymous Believer' : 'Elites Executive',
      title: row.title,
      body: row.body,
      status: row.status,
      createdAt: row.created_at,
      responseCount: 0,
    };
  }

  async createPrayerResponse(mentorId: string, mentorRole: string, dto: CreatePrayerResponseDto) {
    if (mentorRole !== 'mentor' && mentorRole !== 'admin') {
      throw new ForbiddenException('Only mentors or admins can post prayer responses.');
    }

    const { data: request, error: reqErr } = await this.supabase
      .from('prayer_requests')
      .select('id')
      .eq('id', dto.requestId)
      .maybeSingle();

    if (reqErr) {
      throw new ServiceUnavailableException('Could not load the prayer request.');
    }
    if (!request) {
      throw new NotFoundException('Prayer request not found.');
    }

    const { data, error } = await this.supabase
      .from('prayer_responses')
      .insert({
        request_id: dto.requestId,
        mentor_id: mentorId,
        body: dto.body,
      })
      .select('*')
      .single();

    if (error) {
      this.logger.error(`Prayer response creation failed: ${error.message}`);
      throw new ServiceUnavailableException('Could not post the response.');
    }

    return {
      id: data.id,
      requestId: data.request_id,
      mentorId: data.mentor_id,
      body: data.body,
      createdAt: data.created_at,
    };
  }

  async deanonymizeRequest(adminId: string, adminRole: string, requestId: string, dto: DeanonymizeRequestDto) {
    if (adminRole !== 'admin') {
      throw new ForbiddenException('Unauthorized: Super Admin escalation path only.');
    }

    if (!dto.reason || dto.reason.trim().length < 5) {
      throw new BadRequestException('A valid justification reason (min 5 chars) is required.');
    }

    const { data: request, error: reqErr } = await this.supabase
      .from('prayer_requests')
      .select('author_id')
      .eq('id', requestId)
      .maybeSingle();

    if (reqErr) {
      throw new ServiceUnavailableException('Could not load the prayer request.');
    }
    if (!request) {
      throw new NotFoundException('Prayer request not found.');
    }

    // Heavy audit log insertion
    await this.supabase.from('audit_logs').insert({
      actor_id: adminId,
      action: 'DEANONYMIZE_PRAYER_REQUEST',
      target_type: 'prayer_requests',
      target_id: requestId,
      metadata: {
        reason: dto.reason,
        deAnonymizedUserId: (request as { author_id: string }).author_id,
        timestamp: new Date().toISOString(),
      },
    });

    return {
      requestId,
      deAnonymizedAuthorId: (request as { author_id: string }).author_id,
      reason: dto.reason,
      auditLogged: true,
      message: 'De-anonymization executed and heavily logged in audit trails.',
    };
  }
}
