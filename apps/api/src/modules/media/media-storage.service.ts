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
import { RequestPresignedUploadDto } from './dto/request-presigned-url.dto';
import { ConfirmUploadDto } from './dto/confirm-upload.dto';

@Injectable()
export class MediaStorageService {
  private readonly logger = new Logger(MediaStorageService.name);
  private supabase: SupabaseClient;
  private bucketName: string;

  constructor(private readonly configService: ConfigService) {
    const supabaseUrl = this.configService.get<string>('SUPABASE_URL', '');
    const serviceRoleKey = this.configService.get<string>(
      'SUPABASE_SERVICE_ROLE_KEY',
      '',
    );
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

  async generatePresignedUploadUrl(
    mentorId: string,
    dto: RequestPresignedUploadDto,
  ): Promise<{ assetId: string; uploadUrl: string; fileKey: string }> {
    // Generate unique storage path: mentors/{mentorId}/{timestamp}_{filename}
    const sanitizedFileName = dto.fileName.replace(/[^a-zA-Z0-9.-]/g, '_');
    const fileKey = `mentors/${mentorId}/${Date.now()}_${sanitizedFileName}`;

    // Create database record with status 'pending_upload'
    const { data: asset, error: dbError } = await this.supabase
      .from('media_assets')
      .insert({
        mentor_id: mentorId,
        lesson_id: dto.lessonId || null,
        file_name: dto.fileName,
        file_key: fileKey,
        mime_type: dto.mimeType,
        size_bytes: dto.sizeBytes,
        status: 'pending_upload',
        is_paid_content: true,
      })
      .select()
      .single();

    if (dbError) {
      throw new BadRequestException(`Failed to register asset record: ${dbError.message}`);
    }

    // Generate direct-to-R2 upload PUT URL (15-minute expiration)
    // Note: Simulated R2/S3 presigned PUT URL endpoint
    const r2AccountId = this.configService.get<string>('R2_ACCOUNT_ID');
    if (!r2AccountId) {
      throw new BadRequestException('R2 storage is not configured for this deployment.');
    }
    const uploadUrl = `https://${r2AccountId}.r2.cloudflarestorage.com/${this.bucketName}/${fileKey}?X-Amz-Algorithm=AWS4-HMAC-SHA256&X-Amz-Expires=900`;

    this.logger.log(`Issued presigned upload URL for asset ${asset.id} (Mentor ${mentorId})`);

    return {
      assetId: asset.id,
      uploadUrl,
      fileKey,
    };
  }

  async confirmUpload(mentorId: string, dto: ConfirmUploadDto): Promise<any> {
    const { data: asset, error: fetchError } = await this.supabase
      .from('media_assets')
      .select('*')
      .eq('id', dto.assetId)
      .eq('mentor_id', mentorId)
      .single();

    if (fetchError || !asset) {
      throw new NotFoundException('Media asset record not found');
    }

    // Update status to uploaded
    const { data: updatedAsset, error: updateError } = await this.supabase
      .from('media_assets')
      .update({
        status: 'uploaded',
        updated_at: new Date().toISOString(),
      })
      .eq('id', dto.assetId)
      .select()
      .single();

    if (updateError) {
      throw new BadRequestException(`Failed to confirm upload: ${updateError.message}`);
    }

    // If lessonId exists, attach content_url to lesson (never overwrite description)
    if (asset.lesson_id) {
      await this.supabase
        .from('lessons')
        .update({
          content_url: asset.file_key,
          updated_at: new Date().toISOString(),
        })
        .eq('id', asset.lesson_id);
    }

    this.logger.log(`Confirmed upload for asset ${dto.assetId}`);

    return updatedAsset;
  }

  async generateSignedReadUrl(userId: string, assetId: string): Promise<{ playbackUrl: string; expiresAt: string }> {
    const { data: asset, error } = await this.supabase
      .from('media_assets')
      .select('*')
      .eq('id', assetId)
      .single();

    if (error || !asset) {
      throw new NotFoundException('Media asset not found');
    }

    // Check mentor ownership or student enrollment access
    if (asset.mentor_id !== userId) {
      if (asset.lesson_id) {
        // Resolve lesson's module and program ID
        const { data: lessonData } = await this.supabase
          .from('lessons')
          .select('module_id, modules(program_id)')
          .eq('id', asset.lesson_id)
          .single();

        const programId = (lessonData as any)?.modules?.program_id;

        // Verify active enrollment for this specific program
        const query = this.supabase
          .from('enrollments')
          .select('id')
          .eq('student_id', userId)
          .eq('status', 'active');

        if (programId) {
          query.eq('program_id', programId);
        }

        const { data: enrollment } = await query.limit(1);

        if (!enrollment || enrollment.length === 0) {
          throw new ForbiddenException('You must be enrolled in this program to access lesson media');
        }
      } else {
        throw new ForbiddenException('Access denied');
      }
    }

    // Generate short-lived (60-minute) signed streaming URL (HMAC, exp-bound)
    const expiresAt = new Date(Date.now() + 3600 * 1000).toISOString();
    const r2AccountId = this.configService.get<string>('R2_ACCOUNT_ID');
    if (!r2AccountId) {
      throw new BadRequestException('R2 storage is not configured for this deployment.');
    }
    const exp = Math.floor(new Date(expiresAt).getTime() / 1000);
    const token = this.signToken(`${asset.file_key}`, exp);
    const playbackUrl = `https://${r2AccountId}.r2.cloudflarestorage.com/${this.bucketName}/${asset.file_key}?token=${token}`;

    return {
      playbackUrl,
      expiresAt,
    };
  }
}
