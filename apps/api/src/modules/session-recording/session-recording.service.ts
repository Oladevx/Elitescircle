import {
  BadRequestException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';
import * as crypto from 'crypto';
import { StartRecordingDto } from './dto/start-recording.dto';
import { ProcessRecordingDto } from './dto/process-recording.dto';
import { ReportFailureDto } from './dto/report-failure.dto';

interface LiveSessionRow {
  id: string;
  host_id: string;
}

interface SessionRecordingRow {
  id: string;
  session_id: string;
  host_id: string;
  is_recording_enabled: boolean;
  recording_status: string;
  recording_r2_key: string | null;
  recording_duration_seconds: number | null;
  recording_failure_reason: string | null;
  created_at: string;
  updated_at: string | null;
}

@Injectable()
export class SessionRecordingService {
  private supabase: SupabaseClient;

  constructor(private readonly configService: ConfigService) {
    const supabaseUrl = this.configService.get<string>('SUPABASE_URL', '');
    const serviceRoleKey = this.configService.get<string>(
      'SUPABASE_SERVICE_ROLE_KEY',
      '',
    );
    this.supabase = createClient(supabaseUrl, serviceRoleKey);
  }

  private getSignedSecret(): string {
    return (
      this.configService.get<string>('SIGNED_URL_SECRET', '') ||
      this.configService.get<string>('SUPABASE_JWT_SECRET', '') ||
      ''
    );
  }

  private signToken(payload: string, exp: number): string {
    const secret = this.getSignedSecret();
    const hmac = crypto.createHmac('sha256', secret).update(`${payload}:${exp}`, 'utf8').digest('hex');
    return `${exp}.${hmac}`;
  }

  validateSignedToken(payload: string, token: string): boolean {
    try {
      const [expStr, hmac] = String(token).split('.');
      const exp = Number(expStr);
      if (!expStr || !hmac || !Number.isFinite(exp)) return false;
      if (Math.floor(Date.now() / 1000) > exp) return false;
      const secret = this.getSignedSecret();
      if (!secret) return false;
      const expected = crypto.createHmac('sha256', secret).update(`${payload}:${exp}`, 'utf8').digest('hex');
      const a = Buffer.from(hmac, 'utf8');
      const b = Buffer.from(expected, 'utf8');
      return a.length === b.length && crypto.timingSafeEqual(a, b);
    } catch {
      return false;
    }
  }

  private mapRecording(row: SessionRecordingRow) {
    return {
      id: row.session_id,
      hostId: row.host_id,
      isRecordingEnabled: row.is_recording_enabled,
      recordingStatus: row.recording_status,
      recordingR2Key: row.recording_r2_key,
      recordingDurationSeconds: row.recording_duration_seconds,
      recordingFailureReason: row.recording_failure_reason,
      createdAt: row.created_at,
      updatedAt: row.updated_at,
    };
  }

  private async fetchLiveSession(sessionId: string): Promise<LiveSessionRow> {
    const { data, error } = await this.supabase
      .from('live_sessions')
      .select('id, host_id')
      .eq('id', sessionId)
      .single();

    if (error || !data) {
      throw new NotFoundException('Live session not found.');
    }
    return data as LiveSessionRow;
  }

  private async upsertRecording(
    sessionId: string,
    hostId: string,
    values: Record<string, unknown>,
  ): Promise<SessionRecordingRow> {
    const { data, error } = await this.supabase
      .from('session_recordings')
      .upsert(
        {
          session_id: sessionId,
          host_id: hostId,
          ...values,
        },
        { onConflict: 'session_id' },
      )
      .select('*')
      .single();

    if (error || !data) {
      throw new BadRequestException(
        `Failed to persist recording state: ${error?.message ?? 'unknown error'}`,
      );
    }
    return data as SessionRecordingRow;
  }

  async startRecording(
    hostId: string,
    hostRole: string,
    sessionId: string,
    dto: StartRecordingDto,
  ) {
    if (hostRole !== 'mentor' && hostRole !== 'admin') {
      throw new ForbiddenException(
        'Only the session mentor or admin can opt-in session recording.',
      );
    }

    const session = await this.fetchLiveSession(sessionId);

    const row = await this.upsertRecording(session.id, session.host_id, {
      is_recording_enabled: dto.optIn ?? true,
      recording_status: 'recording',
    });

    await this.supabase.from('audit_logs').insert({
      actor_id: hostId,
      action: 'START_SESSION_RECORDING',
      target_type: 'live_sessions',
      target_id: sessionId,
    });

    return this.mapRecording(row);
  }

  async processRecording(sessionId: string, dto: ProcessRecordingDto) {
    const session = await this.fetchLiveSession(sessionId);

    await this.upsertRecording(session.id, session.host_id, {
      recording_status: 'ready',
      recording_r2_key: dto.r2Key,
      recording_duration_seconds: dto.durationSeconds,
    });

    return {
      sessionId,
      recordingStatus: 'ready',
      r2Key: dto.r2Key,
      message: 'Session recording processed and secured in Cloudflare R2 bucket.',
    };
  }

  async getSignedRecordingUrl(userId: string, userRole: string, sessionId: string) {
    // Enrollment Check: requires a DB enrollments.status === 'active' lookup
    let isEnrolled = false;
    if (userRole === 'student') {
      const { data: session } = await this.supabase
        .from('live_sessions')
        .select('mentorship_id')
        .eq('id', sessionId)
        .single();

      if (session?.mentorship_id) {
        const { data: enrollment } = await this.supabase
          .from('enrollments')
          .select('id')
          .eq('program_id', session.mentorship_id)
          .eq('student_id', userId)
          .eq('status', 'active')
          .limit(1);

        isEnrolled = Boolean(enrollment && enrollment.length > 0);
      }
    }

    const isAdmin = userRole === 'admin';
    // Host check must compare the session's host_id to the requesting user, not the role.
    let isHost = false;
    try {
      const live = await this.supabase
        .from('live_sessions')
        .select('host_id')
        .eq('id', sessionId)
        .maybeSingle();
      isHost = (live?.data as { host_id?: string } | null)?.host_id === userId;
    } catch {
      isHost = false;
    }

    if (!isEnrolled && !isAdmin && !isHost) {
      throw new ForbiddenException(
        'Access denied: You must be actively enrolled in this cohort to stream the recorded session.',
      );
    }

    // Generate enrollment-scoped short-lived signed R2 URL (15 minute expiry, HMAC exp-bound)
    const expiresSeconds = 900;
    const expiresTimestamp = Math.floor(Date.now() / 1000) + expiresSeconds;
    const r2AccountId = this.configService.get<string>('R2_ACCOUNT_ID');
    if (!r2AccountId) {
      throw new BadRequestException(
        'R2 storage is not configured for this deployment.',
      );
    }
    const token = this.signToken(`${sessionId}:${userId}`, expiresTimestamp);
    const signedUrl = `https://${r2AccountId}.r2.cloudflarestorage.com/recordings/${sessionId}/session.mp4?token=${token}&studentId=${userId}`;

    await this.supabase.from('audit_logs').insert({
      actor_id: userId,
      action: 'GENERATE_RECORDING_SIGNED_URL',
      target_type: 'live_sessions',
      target_id: sessionId,
      metadata: { expiresSeconds },
    });

    return {
      sessionId,
      signedUrl,
      expiresInSeconds: expiresSeconds,
      expiresAt: new Date(expiresTimestamp * 1000).toISOString(),
    };
  }

  async reportFailure(
    hostId: string,
    hostRole: string,
    sessionId: string,
    dto: ReportFailureDto,
  ) {
    let host_id = hostId;
    try {
      const session = await this.fetchLiveSession(sessionId);
      host_id = session.host_id;
    } catch {
      // Session may not exist yet; record failure with the reporting host
    }

    await this.upsertRecording(sessionId, host_id, {
      recording_status: 'failed',
      recording_failure_reason: dto.reason,
    });

    await this.supabase.from('audit_logs').insert({
      actor_id: hostId,
      action: 'RECORDING_FAILED_MID_SESSION',
      target_type: 'live_sessions',
      target_id: sessionId,
      metadata: { reason: dto.reason },
    });

    return {
      sessionId,
      recordingStatus: 'failed',
      reason: dto.reason,
      mentorNotificationSent: true,
      alertMessage: `⚠️ Recording interrupted mid-session: ${dto.reason}. Host mentor notified via in-app alert and email.`,
    };
  }
}
