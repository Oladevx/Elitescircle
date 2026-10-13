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
import { CreateLiveSessionDto } from './dto/create-live-session.dto';
import { SetOverrideUrlDto } from './dto/set-override-url.dto';
import { LiveKitService } from './livekit.service';

interface LiveSessionRow {
  id: string;
  mentorship_id: string | null;
  booking_id: string | null;
  host_id: string;
  title: string;
  room_name: string;
  server_url: string;
  status: 'scheduled' | 'live' | 'ended';
  scheduled_at: string;
  started_at: string | null;
  ended_at: string | null;
  override_url: string | null;
  created_at: string;
}

@Injectable()
export class LiveSessionsService {
  private readonly logger = new Logger(LiveSessionsService.name);
  private supabase: SupabaseClient;

  constructor(
    private readonly configService: ConfigService,
    private readonly liveKitService: LiveKitService,
  ) {
    this.supabase = createClient(
      this.configService.get<string>('SUPABASE_URL', ''),
      this.configService.get<string>('SUPABASE_SERVICE_ROLE_KEY', ''),
    );
  }

  // Config-driven Jitsi server URL (default meet.jit.si, swap-ready for self-hosted instance)
  private get jitsiServerUrl(): string {
    return this.configService.get<string>('JITSI_SERVER_URL', 'https://meet.jit.si');
  }

  private toSession(row: LiveSessionRow) {
    return {
      id: row.id,
      mentorshipId: row.mentorship_id,
      bookingId: row.booking_id,
      hostId: row.host_id,
      title: row.title,
      roomName: row.room_name,
      serverUrl: row.server_url,
      status: row.status,
      scheduledAt: row.scheduled_at,
      startedAt: row.started_at,
      endedAt: row.ended_at,
      overrideUrl: row.override_url,
      createdAt: row.created_at,
    };
  }

  async createSession(hostId: string, hostRole: string, dto: CreateLiveSessionDto) {
    if (hostRole !== 'mentor' && hostRole !== 'admin') {
      throw new ForbiddenException('Only mentors or admins can host live video sessions.');
    }

    // Unguessable server-generated room name (DB function, UUID-based: collision-safe)
    const prefix = dto.mentorshipId ? `m-${dto.mentorshipId.substring(0, 6)}` : 'consultation';
    const { data: roomName, error: roomErr } = await this.supabase.rpc(
      'generate_unguessable_room_name',
      { p_prefix: prefix },
    );
    if (roomErr || !roomName) {
      throw new ServiceUnavailableException('Could not allocate session room.');
    }

    const { data, error } = await this.supabase
      .from('live_sessions')
      .insert({
        mentorship_id: dto.mentorshipId || null,
        booking_id: dto.bookingId || null,
        host_id: hostId,
        title: dto.title,
        room_name: roomName,
        server_url: this.jitsiServerUrl,
        status: 'scheduled',
        scheduled_at: dto.scheduledAt || new Date().toISOString(),
        override_url: dto.overrideUrl || null,
      })
      .select('*')
      .single();

    if (error) {
      this.logger.error(`Live session creation failed: ${error.message}`);
      throw new ServiceUnavailableException('Could not create live session.');
    }

    const session = this.toSession(data as LiveSessionRow);

    await this.supabase.from('audit_logs').insert({
      actor_id: hostId,
      action: 'CREATE_LIVE_SESSION',
      target_type: 'live_sessions',
      target_id: session.id,
      metadata: { roomName: session.roomName, serverUrl: session.serverUrl },
    });

    return session;
  }

  async joinSession(userId: string, userRole: string, sessionId: string) {
    const { data, error } = await this.supabase
      .from('live_sessions')
      .select('*')
      .eq('id', sessionId)
      .neq('status', 'ended')
      .maybeSingle();

    if (error) {
      throw new ServiceUnavailableException('Could not load live session.');
    }
    if (!data) {
      throw new NotFoundException('Live session not found or has ended.');
    }
    const session = data as LiveSessionRow;

    // Server-Side Access Gate: host, admin, active enrollment, or owned booking
    const isHost = session.host_id === userId;
    const isAdmin = userRole === 'admin';

    if (!isHost && !isAdmin) {
      const allowed = await this.isParticipant(userId, session);
      if (!allowed) {
        throw new ForbiddenException(
          'Access denied: You must be actively enrolled in this program to join the live video session.',
        );
      }
    }

    // Mark live status on first join
    if (session.status === 'scheduled') {
      await this.supabase
        .from('live_sessions')
        .update({ status: 'live', started_at: new Date().toISOString() })
        .eq('id', session.id);
      session.status = 'live';
    }

    return {
      sessionId: session.id,
      title: session.title,
      roomName: session.room_name,
      serverUrl: session.server_url,
      isHost,
      overrideUrl: session.override_url,
      jitsiConfig: {
        disableDeepLinking: true,
        enableWelcomePage: false,
        enableClosePage: false,
      },
    };
  }

  async getLiveKitToken(userId: string, userName: string, userRole: string, sessionId: string) {
    const { data, error } = await this.supabase
      .from('live_sessions')
      .select('*')
      .eq('id', sessionId)
      .neq('status', 'ended')
      .maybeSingle();

    if (error) {
      throw new ServiceUnavailableException('Could not load live session.');
    }
    if (!data) {
      throw new NotFoundException('Live session not found or has ended.');
    }
    const session = data as LiveSessionRow;

    const isHost = session.host_id === userId || userRole === 'admin';
    if (!isHost) {
      const allowed = await this.isParticipant(userId, session);
      if (!allowed) {
        throw new ForbiddenException(
          'Access denied: You must be actively enrolled in this program to join the live video session.',
        );
      }
    }

    // Audio-first fellowship room: everyone publishes mic, nobody publishes video.
    const tokenResult = await this.liveKitService.generateToken({
      roomName: session.room_name,
      participantIdentity: userId,
      participantName: userName || (isHost ? 'Host Mentor' : 'Disciple'),
      isHost,
      canPublish: true,
    });

    return {
      sessionId: session.id,
      title: session.title,
      roomName: session.room_name,
      token: tokenResult.token,
      serverUrl: tokenResult.serverUrl,
      isHost,
      overrideUrl: session.override_url,
    };
  }

  async setOverrideUrl(hostId: string, hostRole: string, sessionId: string, dto: SetOverrideUrlDto) {
    const session = await this.requireSession(sessionId);

    if (session.host_id !== hostId && hostRole !== 'admin') {
      throw new ForbiddenException('Only the session host mentor or admin can set emergency fallback link.');
    }

    const { error } = await this.supabase
      .from('live_sessions')
      .update({ override_url: dto.overrideUrl })
      .eq('id', sessionId);

    if (error) {
      throw new ServiceUnavailableException('Could not set override URL.');
    }

    await this.supabase.from('audit_logs').insert({
      actor_id: hostId,
      action: 'SET_EMERGENCY_VIDEO_OVERRIDE',
      target_type: 'live_sessions',
      target_id: sessionId,
      metadata: { overrideUrl: dto.overrideUrl },
    });

    return {
      sessionId,
      overrideUrl: dto.overrideUrl,
      message: 'Emergency Zoom/Meet override URL active for all participants.',
    };
  }

  async endSession(hostId: string, hostRole: string, sessionId: string) {
    const session = await this.requireSession(sessionId);

    if (session.host_id !== hostId && hostRole !== 'admin') {
      throw new ForbiddenException('Only the host mentor or admin can end the session for all.');
    }

    const { error } = await this.supabase
      .from('live_sessions')
      .update({ status: 'ended', ended_at: new Date().toISOString() })
      .eq('id', sessionId);

    if (error) {
      throw new ServiceUnavailableException('Could not end live session.');
    }

    await this.supabase.from('audit_logs').insert({
      actor_id: hostId,
      action: 'END_LIVE_SESSION_FOR_ALL',
      target_type: 'live_sessions',
      target_id: sessionId,
    });

    return {
      sessionId,
      status: 'ended',
      message: 'Live session ended for all participants.',
    };
  }

  /** Recording state lives in `session_recordings` (status ready), not on live_sessions. */
  async getSessionRecording(sessionId: string) {
    const { data, error } = await this.supabase
      .from('session_recordings')
      .select('session_id, recording_status, recording_r2_key, recording_duration_seconds')
      .eq('session_id', sessionId)
      .eq('recording_status', 'ready')
      .maybeSingle();
    if (error) {
      throw new ServiceUnavailableException('Could not load session recording.');
    }
    if (!data) {
      throw new NotFoundException('Recording is not available for this session.');
    }
    return data;
  }

  private async requireSession(sessionId: string): Promise<LiveSessionRow> {
    const { data, error } = await this.supabase
      .from('live_sessions')
      .select('*')
      .eq('id', sessionId)
      .maybeSingle();

    if (error) {
      throw new ServiceUnavailableException('Could not load live session.');
    }
    if (!data) {
      throw new NotFoundException('Live session not found.');
    }
    return data as LiveSessionRow;
  }

  /** Active enrollment in the linked program, or a confirmed owned booking. */
  private async isParticipant(userId: string, session: LiveSessionRow): Promise<boolean> {
    if (session.mentorship_id) {
      const { data: enrollment } = await this.supabase
        .from('enrollments')
        .select('id')
        .eq('program_id', session.mentorship_id)
        .eq('student_id', userId)
        .eq('status', 'active')
        .maybeSingle();
      if (enrollment) return true;
    }

    if (session.booking_id) {
      const { data: booking } = await this.supabase
        .from('bookings')
        .select('id')
        .eq('id', session.booking_id)
        .eq('student_id', userId)
        .eq('status', 'confirmed')
        .maybeSingle();
      if (booking) return true;
    }

    return false;
  }
}
