import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { AccessToken } from 'livekit-server-sdk';

@Injectable()
export class LiveKitService {
  private readonly logger = new Logger(LiveKitService.name);

  constructor(private readonly configService: ConfigService) {}

  private get apiKey(): string {
    return this.configService.get<string>('LIVEKIT_API_KEY', '');
  }

  private get apiSecret(): string {
    return this.configService.get<string>('LIVEKIT_API_SECRET', '');
  }

  get serverUrl(): string {
    return this.configService.get<string>('LIVEKIT_URL', '');
  }

  get isConfigured(): boolean {
    return !!this.apiKey && !!this.apiSecret && !!this.serverUrl;
  }

  /**
   * Audio-only by design: every participant gets publish + subscribe so 1-1
   * voice calls are two-way. Video is never published — clients must never
   * enable the camera (see AudioCallScreen). `isHost` is kept only for
   * display-name fallback and future room-admin use; it no longer gates
   * `canPublish` (gating it muted the callee).
   */
  async generateToken(params: {
    roomName: string;
    participantIdentity: string;
    participantName: string;
    isHost?: boolean;
    canPublish?: boolean;
  }): Promise<{ token: string; serverUrl: string; roomName: string }> {
    if (!this.isConfigured) {
      throw new Error(
        'LIVEKIT_API_KEY, LIVEKIT_API_SECRET and LIVEKIT_URL must be configured.',
      );
    }

    try {
      const at = new AccessToken(this.apiKey, this.apiSecret, {
        identity: params.participantIdentity,
        name: params.participantName,
        ttl: '4h',
      });

      at.addGrant({
        roomJoin: true,
        room: params.roomName,
        canPublish: params.canPublish ?? true,
        canSubscribe: true,
        canPublishData: true,
      });

      const token = await at.toJwt();
      return {
        token,
        serverUrl: this.serverUrl,
        roomName: params.roomName,
      };
    } catch (error) {
      this.logger.error(`Error generating LiveKit token: ${error.message}`);
      throw error;
    }
  }
}
