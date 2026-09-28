import {
  Injectable,
  Logger,
  BadRequestException,
  ForbiddenException,
  NotFoundException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';
import * as crypto from 'crypto';

/**
 * Entitlement-checked, short-lived signed download/playback URLs for
 * purchased digital products and opt-in session recordings.
 */
@Injectable()
export class DownloadsService {
  private readonly logger = new Logger(DownloadsService.name);
  private readonly supabase: SupabaseClient;
  private readonly bucketName: string;

  constructor(private readonly configService: ConfigService) {
    const supabaseUrl = this.configService.get<string>('SUPABASE_URL', '');
    const serviceRoleKey = this.configService.get<string>('SUPABASE_SERVICE_ROLE_KEY', '');
    this.supabase = createClient(supabaseUrl, serviceRoleKey);
    this.bucketName = this.configService.get<string>('R2_BUCKET_NAME', 'elitescircle-media');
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

  private signedUrl(fileKey: string, scope: string): { url: string; expiresAt: string } {
    const r2AccountId = this.configService.get<string>('R2_ACCOUNT_ID');
    if (!r2AccountId) {
      throw new BadRequestException('R2 storage is not configured for this deployment.');
    }
    const expiresAt = new Date(Date.now() + 15 * 60 * 1000).toISOString();
    const exp = Math.floor(new Date(expiresAt).getTime() / 1000);
    const token = this.signToken(`${scope}:${fileKey}`, exp);
    const url =
      `https://${r2AccountId}.r2.cloudflarestorage.com/${this.bucketName}/${fileKey}` +
      `?token=${token}`;
    return { url, expiresAt };
  }

  async getDigitalProductDownloadUrl(userId: string, productId: string) {
    // Verify a paid order exists for this buyer — permanent entitlement.
    const { data: order } = await this.supabase
      .from('digital_orders')
      .select('id')
      .eq('product_id', productId)
      .eq('buyer_id', userId)
      .eq('status', 'paid')
      .limit(1);

    if (!order || order.length === 0) {
      throw new ForbiddenException('You must purchase this product before downloading it.');
    }

    const { data: product, error } = await this.supabase
      .from('digital_products')
      .select('id, title, r2_file_key')
      .eq('id', productId)
      .single();

    if (error || !product) {
      throw new NotFoundException('Product not found');
    }
    if (!product.r2_file_key) {
      throw new NotFoundException('No downloadable file is attached to this product.');
    }

    this.logger.log(`Issued download URL for product ${productId} to user ${userId}`);
    return {
      downloadUrl: this.signedUrl(product.r2_file_key, 'download'),
      fileName: product.title,
    };
  }

  async getSessionRecordingUrl(userId: string, userRole: string, sessionId: string) {
    const { data: session, error } = await this.supabase
      .from('live_sessions')
      .select('*')
      .eq('id', sessionId)
      .single();

    if (error || !session) {
      throw new NotFoundException('Live session not found');
    }

    // Access gate mirrors the live_sessions RLS policy: host, admin,
    // actively enrolled student, or confirmed booking participant.
    let authorized = session.host_id === userId || userRole === 'admin';

    if (!authorized && session.mentorship_id) {
      const { data: enrollment } = await this.supabase
        .from('enrollments')
        .select('id')
        .eq('program_id', session.mentorship_id)
        .eq('student_id', userId)
        .eq('status', 'active')
        .limit(1);
      authorized = !!enrollment && enrollment.length > 0;
    }

    if (!authorized && session.booking_id) {
      const { data: booking } = await this.supabase
        .from('bookings')
        .select('id')
        .eq('id', session.booking_id)
        .eq('student_id', userId)
        .eq('status', 'confirmed')
        .limit(1);
      authorized = !!booking && booking.length > 0;
    }

    if (!authorized) {
      throw new ForbiddenException('You do not have access to this session recording.');
    }

    // Recording state lives in `session_recordings` (status ready), not on live_sessions.
    const { data: recording, error: recError } = await this.supabase
      .from('session_recordings')
      .select('recording_r2_key, recording_status')
      .eq('session_id', sessionId)
      .eq('recording_status', 'ready')
      .maybeSingle();

    if (recError || !recording?.recording_r2_key) {
      throw new NotFoundException('Recording is not available for this session.');
    }

    this.logger.log(`Issued recording playback URL for session ${sessionId} to user ${userId}`);
    return this.signedUrl((recording as any).recording_r2_key, 'recording_playback');
  }
}
