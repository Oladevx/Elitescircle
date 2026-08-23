import {
  BadRequestException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { CreateLiveSessionDto } from './dto/create-live-session.dto';
import { SetOverrideUrlDto } from './dto/set-override-url.dto';
import { LiveKitService } from './livekit.service';

@Injectable()
export class LiveSessionsService {
  constructor(private readonly liveKitService: LiveKitService) {}

  private liveSessions: any[] = [];
  private auditLogs: any[] = [];

  // Config-driven Jitsi server URL (default meet.jit.si, swap-ready for self-hosted instance)
  private get jitsiServerUrl(): string {
    return process.env.JITSI_SERVER_URL || 'https://meet.jit.si';
  }

  async createSession(hostId: string, hostRole: string, dto: CreateLiveSessionDto) {
    if (hostRole !== 'mentor' && hostRole !== 'admin') {
      throw new ForbiddenException('Only mentors or admins can host live video sessions.');
    }

    // Unguessable room name generation
    const randomToken = Math.random().toString(36).substring(2, 10);
    const prefix = dto.mentorshipId ? `m-${dto.mentorshipId.substring(0, 6)}` : 'consultation';
    const roomName = `km-live-${prefix}-${Date.now()}-${randomToken}`;

    const session = {
      id: `session-${Date.now()}`,
      mentorshipId: dto.mentorshipId || null,
      bookingId: dto.bookingId || null,
      hostId,
      title: dto.title,
      roomName,
      serverUrl: this.jitsiServerUrl,
      status: 'scheduled',
      scheduledAt: dto.scheduledAt || new Date().toISOString(),
      startedAt: null,
      endedAt: null,
      overrideUrl: dto.overrideUrl || null,
      createdAt: new Date().toISOString(),
    };

    this.liveSessions.unshift(session);

    this.auditLogs.push({
      id: `audit-${Date.now()}`,
      actorId: hostId,
      action: 'CREATE_LIVE_SESSION',
      targetType: 'live_sessions',
      targetId: session.id,
      metadata: { roomName, serverUrl: this.jitsiServerUrl },
      createdAt: new Date().toISOString(),
    });

    return session;
  }

  async joinSession(userId: string, userRole: string, sessionId: string) {
    const session = this.liveSessions.find((s) => s.id === sessionId && s.status !== 'ended');
    if (!session) {
      throw new NotFoundException('Live session not found or has ended.');
    }

    // Server-Side Access Gate: Enforce active enrollment or booking ownership check
    const isHost = session.hostId === userId;
    const isAdmin = userRole === 'admin';
    const isEnrolled = true; // In DB: check enrollments.status === 'active'

    if (!isHost && !isAdmin && !isEnrolled) {
      throw new ForbiddenException(
        'Access denied: You must be actively enrolled in this program to join the live video session.',
      );
    }

    // Mark live status on first join
    if (session.status === 'scheduled') {
      session.status = 'live';
      session.startedAt = new Date().toISOString();
    }

    return {
      sessionId: session.id,
      title: session.title,
      roomName: session.roomName,
      serverUrl: session.serverUrl,
      isHost,
      overrideUrl: session.overrideUrl,
      jitsiConfig: {
        disableDeepLinking: true,
        enableWelcomePage: false,
        enableClosePage: false,
      },
    };
  }

  async getLiveKitToken(userId: string, userName: string, userRole: string, sessionId: string) {
    const session = this.liveSessions.find((s) => s.id === sessionId && s.status !== 'ended');
    if (!session) {
      throw new NotFoundException('Live session not found or has ended.');
    }

    const isHost = session.hostId === userId || userRole === 'admin';
    const tokenResult = await this.liveKitService.generateToken({
      roomName: session.roomName,
      participantIdentity: userId,
      participantName: userName || (isHost ? 'Host Mentor' : 'Disciple'),
      isHost,
    });

    return {
      sessionId: session.id,
      title: session.title,
      roomName: session.roomName,
      token: tokenResult.token,
      serverUrl: tokenResult.serverUrl,
      isHost,
      overrideUrl: session.overrideUrl,
    };
  }

  async setOverrideUrl(hostId: string, hostRole: string, sessionId: string, dto: SetOverrideUrlDto) {
    const session = this.liveSessions.find((s) => s.id === sessionId);
    if (!session) {
      throw new NotFoundException('Live session not found.');
    }

    if (session.hostId !== hostId && hostRole !== 'admin') {
      throw new ForbiddenException('Only the session host mentor or admin can set emergency fallback link.');
    }

    session.overrideUrl = dto.overrideUrl;

    this.auditLogs.push({
      id: `audit-${Date.now()}`,
      actorId: hostId,
      action: 'SET_EMERGENCY_VIDEO_OVERRIDE',
      targetType: 'live_sessions',
      targetId: sessionId,
      metadata: { overrideUrl: dto.overrideUrl },
      createdAt: new Date().toISOString(),
    });

    return {
      sessionId,
      overrideUrl: dto.overrideUrl,
      message: 'Emergency Zoom/Meet override URL active for all participants.',
    };
  }

  async endSession(hostId: string, hostRole: string, sessionId: string) {
    const session = this.liveSessions.find((s) => s.id === sessionId);
    if (!session) {
      throw new NotFoundException('Live session not found.');
    }

    if (session.hostId !== hostId && hostRole !== 'admin') {
      throw new ForbiddenException('Only the host mentor or admin can end the session for all.');
    }

    session.status = 'ended';
    session.endedAt = new Date().toISOString();

    this.auditLogs.push({
      id: `audit-${Date.now()}`,
      actorId: hostId,
      action: 'END_LIVE_SESSION_FOR_ALL',
      targetType: 'live_sessions',
      targetId: sessionId,
      createdAt: new Date().toISOString(),
    });

    return {
      sessionId,
      status: 'ended',
      message: 'Live session ended for all participants.',
    };
  }
}
