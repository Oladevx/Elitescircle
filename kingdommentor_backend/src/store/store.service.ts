import { Injectable, BadRequestException, ForbiddenException, NotFoundException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';
import { StorageService } from '../storage/storage.service';

@Injectable()
export class StoreService {
  private supabase: SupabaseClient;

  constructor(
    private configService: ConfigService,
    private storageService: StorageService,
  ) {
    const url = this.configService.get<string>('SUPABASE_URL') || 'https://placeholder.supabase.co';
    const serviceKey = this.configService.get<string>('SUPABASE_SERVICE_ROLE_KEY') || 'placeholder-service-key';
    this.supabase = createClient(url, serviceKey);
  }

  async getDownloadUrl(purchaseId: string, buyerId: string) {
    // 1. Fetch purchase record & product details
    const { data: purchase, error } = await this.supabase
      .from('product_purchases')
      .select('*, digital_products(*)')
      .eq('id', purchaseId)
      .maybeSingle();

    if (error || !purchase) {
      throw new NotFoundException('Purchase record not found');
    }

    if (purchase.buyer_id !== buyerId) {
      throw new ForbiddenException('Unauthorized: You do not own this digital product');
    }

    if (purchase.status !== 'completed') {
      throw new BadRequestException('Purchase status is not completed');
    }

    if (purchase.download_count >= purchase.max_downloads_allowed) {
      throw new BadRequestException(`Maximum download limit of ${purchase.max_downloads_allowed} reached`);
    }

    // 2. Increment download count & log
    await this.supabase
      .from('product_purchases')
      .update({ download_count: purchase.download_count + 1 })
      .eq('id', purchaseId);

    await this.supabase
      .from('product_download_logs')
      .insert({ purchase_id: purchaseId });

    // 3. Generate presigned R2 download URL (expires in 15 mins)
    const product = purchase.digital_products;
    const downloadUrl = await this.storageService.getPresignedReadUrl(product.r2_file_key, 900);

    return {
      downloadUrl,
      title: product.title,
      productType: product.product_type,
      downloadCount: purchase.download_count + 1,
      maxDownloadsAllowed: purchase.max_downloads_allowed,
    };
  }
}
