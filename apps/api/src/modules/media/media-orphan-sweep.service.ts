import { Injectable, Logger } from '@nestjs/common';
import { Cron, CronExpression } from '@nestjs/schedule';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';

@Injectable()
export class MediaOrphanSweepService {
  private readonly logger = new Logger(MediaOrphanSweepService.name);
  private supabase: SupabaseClient;

  constructor(private readonly configService: ConfigService) {
    const supabaseUrl = this.configService.get<string>('SUPABASE_URL', '');
    const serviceRoleKey = this.configService.get<string>(
      'SUPABASE_SERVICE_ROLE_KEY',
      '',
    );
    this.supabase = createClient(supabaseUrl, serviceRoleKey);
  }

  @Cron(CronExpression.EVERY_HOUR)
  async handleOrphanedUploadSweep() {
    this.logger.log('Executing scheduled orphan upload sweep job...');

    const twentyFourHoursAgo = new Date(Date.now() - 24 * 3600 * 1000).toISOString();

    const { data: pendingAssets, error } = await this.supabase
      .from('media_assets')
      .select('*')
      .eq('status', 'pending_upload')
      .lt('created_at', twentyFourHoursAgo);

    if (error || !pendingAssets || pendingAssets.length === 0) {
      this.logger.log('No pending orphaned uploads found.');
      return;
    }

    this.logger.log(`Found ${pendingAssets.length} pending uploads older than 24 hours. Reconciling status...`);

    for (const asset of pendingAssets) {
      // In production: S3 HeadObjectCommand checks if object exists in R2 bucket
      // Here: if unconfirmed after 24 hours, mark status as 'orphaned'
      await this.supabase
        .from('media_assets')
        .update({
          status: 'orphaned',
          updated_at: new Date().toISOString(),
        })
        .eq('id', asset.id);

      this.logger.warn(`Marked asset ${asset.id} (${asset.file_key}) as orphaned.`);
    }
  }
}
