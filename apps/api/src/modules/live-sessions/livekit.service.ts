import { Injectable, Logger } from '@nestjs/common';
import { AccessToken } from 'livekit-server-sdk';

@Injectable()
export class LiveKitService {
  private readonly logger = new Logger(LiveKitService.name);

  private get apiKey(): string {
    return process.env.LIVEKIT_API_KEY || 'APIHm5ofEvyyVin';
  }

  private get apiSecret(): string {
    return (
      process.env.LIVEKIT_API_SECRET ||
      'mgoOFccT3it2n0174tG2kYePgF50eCfVCYRKAgnJMfnB'
    );
  }

  get serverUrl(): string {
    return (
      process.env.LIVEKIT_URL || 'wss://elitescircle-bcopoeq0.livekit.cloud'
    );
  }

  get isConfigured(): boolean {
    return !!process.env.LIVEKIT_API_KEY && !!process.env.LIVEKIT_API_SECRET;
  }

  async generateToken(params: {
    roomName: string;
    participantIdentity: string;
    participantName: string;
    isHost?: boolean;
  }): Promise<{ token: string; serverUrl: string; roomName: string }> {
    try {
      const at = new AccessToken(this.apiKey, this.apiSecret, {
        identity: params.participantIdentity,
        name: params.participantName,
        ttl: '4h',
      });

      at.addGrant({
        roomJoin: true,
        room: params.roomName,
        canPublish: params.isHost ?? true,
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
