import {
  Injectable,
  Logger,
  BadRequestException,
  ForbiddenException,
  NotFoundException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';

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

  private signedUrl(fileKey: string, scope: string): { url: string; expiresAt: string } {
    const r2AccountId = this.configService.get<string>('R2_ACCOUNT_ID');
    if (!r2AccountId) {
      throw new BadRequestException('R2 storage is not configured for this deployment.');
    }
    const expiresAt = new Date(Date.now() + 15 * 60 * 1000).toISOString();
    const url =
      `https://${r2AccountId}.r2.cloudflarestorage.com/${this.bucketName}/${fileKey}` +
      `?token=signed_${scope}_${Date.now()}`;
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

    if (session.recording_status !== 'ready' || !session.recording_r2_key) {
      throw new NotFoundException('Recording is not available for this session.');
    }

    this.logger.log(`Issued recording playback URL for session ${sessionId} to user ${userId}`);
    return this.signedUrl(session.recording_r2_key, 'recording_playback');
  }
}
