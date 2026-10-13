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
import { randomUUID } from 'crypto';
import { LiveKitService } from '../live-sessions/livekit.service';
import { NotificationsService } from '../notifications/notifications.service';
import { CreateCallDto } from './dto/create-call.dto';

export interface CallRow {
  id: string;
  room_name: string;
  caller_id: string;
  callee_id: string;
  status: 'ringing' | 'accepted' | 'declined' | 'ended' | 'missed';
  started_at: string | null;
  answered_at: string | null;
  ended_at: string | null;
  created_at: string;
}

/** A call ringing longer than this is auto-marked missed. */
const RINGING_TIMEOUT_MS = 45_000;

@Injectable()
export class CallsService {
  private readonly logger = new Logger(CallsService.name);
  private supabase: SupabaseClient;

  constructor(
    private readonly configService: ConfigService,
    private readonly liveKitService: LiveKitService,
    private readonly notificationsService: NotificationsService,
  ) {
    this.supabase = createClient(
      this.configService.get<string>('SUPABASE_URL', ''),
      this.configService.get<string>('SUPABASE_SERVICE_ROLE_KEY', ''),
    );
  }

  private toCall(row: CallRow) {
    return {
      id: row.id,
      roomName: row.room_name,
      callerId: row.caller_id,
      calleeId: row.callee_id,
      status: row.status,
      startedAt: row.started_at,
      answeredAt: row.answered_at,
      endedAt: row.ended_at,
      createdAt: row.created_at,
    };
  }

  /** Expire stale ringing calls so missed calls don't ring forever. */
  private async expireStaleRinging(): Promise<void> {
    const cutoff = new Date(Date.now() - RINGING_TIMEOUT_MS).toISOString();
    await this.supabase
      .from('calls')
      .update({ status: 'missed', ended_at: new Date().toISOString() })
      .eq('status', 'ringing')
      .lt('created_at', cutoff);
  }

  async startCall(callerId: string, dto: CreateCallDto) {
    if (dto.calleeId === callerId) {
      throw new BadRequestException('You cannot call yourself.');
    }

    // Callee must exist
    const { data: callee } = await this.supabase
      .from('profiles')
      .select('id')
      .eq('id', dto.calleeId)
      .maybeSingle();
    if (!callee) {
      throw new NotFoundException('Call recipient not found.');
    }

    await this.expireStaleRinging();

    // Block if the callee already has a live incoming call
    const { data: busy } = await this.supabase
      .from('calls')
      .select('id')
      .eq('callee_id', dto.calleeId)
      .in('status', ['ringing', 'accepted'])
      .maybeSingle();
    if (busy) {
      throw new BadRequestException('Recipient is currently on another call.');
    }

    const roomName = `km-call-${randomUUID()}`;
    const { data, error } = await this.supabase
      .from('calls')
      .insert({
        room_name: roomName,
        caller_id: callerId,
        callee_id: dto.calleeId,
        status: 'ringing',
      })
      .select('*')
      .single();

    if (error) {
      this.logger.error(`Call creation failed: ${error.message}`);
      throw new ServiceUnavailableException('Could not start call.');
    }

    const call = this.toCall(data as CallRow);

    // Push notification for the incoming call (best-effort — realtime event is the primary signal)
    this.notificationsService
      .sendNotification({
        userId: dto.calleeId,
        type: 'INCOMING_CALL',
        title: '📞 Incoming Voice Call',
        body: 'You have an incoming mentor call.',
        channels: ['fcm_push'],
        data: { callId: call.id, roomName: call.roomName, callerId },
      })
      .catch((err) =>
        this.logger.warn(`Incoming call push failed: ${err?.message ?? err}`),
      );

    return call;
  }

  async acceptCall(userId: string, callId: string) {
    const call = await this.requireCall(callId, userId);
    if (call.callee_id !== userId) {
      throw new ForbiddenException('Only the recipient can accept the call.');
    }
    if (call.status !== 'ringing') {
      throw new BadRequestException(`Call is no longer ringing (status: ${call.status}).`);
    }

    const now = new Date().toISOString();
    const { error } = await this.supabase
      .from('calls')
      .update({ status: 'accepted', answered_at: now, started_at: now })
      .eq('id', callId)
      .eq('status', 'ringing');

    if (error) {
      throw new ServiceUnavailableException('Could not accept call.');
    }
    return { ...call, status: 'accepted', answeredAt: now, startedAt: now };
  }

  async declineCall(userId: string, callId: string) {
    const call = await this.requireCall(callId, userId);
    if (call.callee_id !== userId) {
      throw new ForbiddenException('Only the recipient can decline the call.');
    }
    if (call.status !== 'ringing') {
      throw new BadRequestException(`Call is no longer ringing (status: ${call.status}).`);
    }

    const { error } = await this.supabase
      .from('calls')
      .update({ status: 'declined', ended_at: new Date().toISOString() })
      .eq('id', callId)
      .eq('status', 'ringing');

    if (error) {
      throw new ServiceUnavailableException('Could not decline call.');
    }
    return { ...call, status: 'declined', endedAt: new Date().toISOString() };
  }

  /** Either participant can end (also serves as caller cancel while ringing). */
  async endCall(userId: string, callId: string) {
    const call = await this.requireCall(callId, userId);

    if (call.status === 'ended' || call.status === 'declined' || call.status === 'missed') {
      return this.toCall(call);
    }

    const { error } = await this.supabase
      .from('calls')
      .update({ status: 'ended', ended_at: new Date().toISOString() })
      .eq('id', callId)
      .in('status', ['ringing', 'accepted']);

    if (error) {
      throw new ServiceUnavailableException('Could not end call.');
    }
    return { ...this.toCall(call), status: 'ended', endedAt: new Date().toISOString() };
  }

  async getCallToken(userId: string, callId: string, displayName: string) {
    const call = await this.requireCall(callId, userId);
    if (call.status !== 'accepted' && call.status !== 'ringing') {
      throw new BadRequestException(`Call is not joinable (status: ${call.status}).`);
    }

    const isCaller = call.caller_id === userId;
    // Audio-only 1-1 call: BOTH sides must publish their microphone.
    const tokenResult = await this.liveKitService.generateToken({
      roomName: call.room_name,
      participantIdentity: userId,
      participantName: displayName || (isCaller ? 'Caller' : 'Recipient'),
      isHost: isCaller,
      canPublish: true,
    });

    return {
      callId: call.id,
      roomName: call.room_name,
      token: tokenResult.token,
      serverUrl: tokenResult.serverUrl,
      status: call.status,
    };
  }

  async getCallHistory(userId: string, limit = 50) {
    await this.expireStaleRinging();

    const { data, error } = await this.supabase
      .from('calls')
      .select('*')
      .or(`caller_id.eq.${userId},callee_id.eq.${userId}`)
      .order('created_at', { ascending: false })
      .limit(limit);

    if (error) {
      throw new ServiceUnavailableException('Could not load call history.');
    }

    return (data || []).map((row: CallRow) => ({
      ...this.toCall(row),
      direction: row.caller_id === userId ? 'outgoing' : 'incoming',
    }));
  }

  private async requireCall(callId: string, userId: string): Promise<CallRow> {
    const { data, error } = await this.supabase
      .from('calls')
      .select('*')
      .eq('id', callId)
      .maybeSingle();

    if (error) {
      throw new ServiceUnavailableException('Could not load call.');
    }
    if (!data) {
      throw new NotFoundException('Call not found.');
    }

    const call = data as CallRow;
    if (call.caller_id !== userId && call.callee_id !== userId) {
      throw new ForbiddenException('You are not a participant in this call.');
    }
    return call;
  }
}
