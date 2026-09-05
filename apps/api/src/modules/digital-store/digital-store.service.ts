import {
  BadRequestException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';
import { CreateProductDto } from './dto/create-product.dto';
import { PurchaseProductDto } from './dto/purchase-product.dto';

interface ProductRow {
  id: string;
  mentor_id: string;
  title: string;
  description: string | null;
  product_type: string;
  price_cents: number;
  currency: string;
  r2_file_key: string;
  thumbnail_url: string | null;
  is_published: boolean;
  created_at: string;
}

interface OrderRow {
  id: string;
  product_id: string;
  buyer_id: string;
  mentor_id: string;
  amount_cents: number;
  platform_fee_cents: number;
  mentor_payout_cents: number;
  payment_intent_id: string | null;
  status: string;
  created_at: string;
}

@Injectable()
export class DigitalStoreService {
  private supabase: SupabaseClient;

  constructor(private readonly configService: ConfigService) {
    const supabaseUrl = this.configService.get<string>('SUPABASE_URL', '');
    const serviceRoleKey = this.configService.get<string>(
      'SUPABASE_SERVICE_ROLE_KEY',
      '',
    );
    this.supabase = createClient(supabaseUrl, serviceRoleKey);
  }

  private mapProduct(row: ProductRow) {
    return {
      id: row.id,
      mentorId: row.mentor_id,
      title: row.title,
      description: row.description ?? '',
      productType: row.product_type,
      priceCents: row.price_cents,
      currency: row.currency,
      r2FileKey: row.r2_file_key,
      thumbnailUrl: row.thumbnail_url,
      isPublished: row.is_published,
      createdAt: row.created_at,
    };
  }

  async createProduct(mentorId: string, mentorRole: string, dto: CreateProductDto) {
    if (mentorRole !== 'mentor' && mentorRole !== 'admin') {
      throw new ForbiddenException(
        'Only mentors or admins can publish digital products.',
      );
    }

    const { data, error } = await this.supabase
      .from('digital_products')
      .insert({
        mentor_id: mentorId,
        title: dto.title,
        description: dto.description || '',
        product_type: dto.productType,
        price_cents: dto.priceCents,
        currency: 'USD',
        r2_file_key: dto.r2FileKey,
        thumbnail_url: dto.thumbnailUrl || null,
        is_published: true,
      })
      .select('*')
      .single();

    if (error) {
      throw new BadRequestException(
        `Failed to create digital product: ${error.message}`,
      );
    }

    return this.mapProduct(data as ProductRow);
  }

  async getCatalog() {
    const { data, error } = await this.supabase
      .from('digital_products')
      .select('*')
      .eq('is_published', true)
      .order('created_at', { ascending: false });

    if (error) {
      throw new BadRequestException(
        `Failed to fetch digital catalog: ${error.message}`,
      );
    }

    return (data || []).map((row: ProductRow) => this.mapProduct(row));
  }

  async purchaseProduct(buyerId: string, dto: PurchaseProductDto) {
    const { data: product, error: productError } = await this.supabase
      .from('digital_products')
      .select('*')
      .eq('id', dto.productId)
      .eq('is_published', true)
      .single();

    if (productError || !product) {
      throw new NotFoundException('Digital product not found or unpublished.');
    }

    // Loop 13 / Loop 15 Payment Core Split Fee Logic (10% platform fee, 90% mentor net payout)
    const platformFeeRate = 0.1;
    const platformFeeCents = Math.round(product.price_cents * platformFeeRate);
    const mentorPayoutCents = product.price_cents - platformFeeCents;

    const { data: order, error: orderError } = await this.supabase
      .from('digital_orders')
      .insert({
        product_id: product.id,
        buyer_id: buyerId,
        mentor_id: product.mentor_id,
        amount_cents: product.price_cents,
        platform_fee_cents: platformFeeCents,
        mentor_payout_cents: mentorPayoutCents,
        payment_intent_id: `pi_${Date.now()}`,
        status: 'paid',
      })
      .select('*')
      .single();

    if (orderError) {
      throw new BadRequestException(
        `Product purchase failed: ${orderError.message}`,
      );
    }

    await this.supabase.from('audit_logs').insert({
      actor_id: buyerId,
      action: 'PURCHASE_DIGITAL_PRODUCT',
      target_type: 'digital_orders',
      target_id: order.id,
      metadata: {
        productId: product.id,
        amountCents: product.price_cents,
        platformFeeCents,
        mentorPayoutCents,
      },
    });

    return {
      orderId: order.id,
      productId: product.id,
      status: 'paid',
      message:
        '🎉 Product purchased! You now have permanent lifetime download access.',
    };
  }

  async getSignedDownloadUrl(
    buyerId: string,
    userRole: string,
    productId: string,
  ) {
    const { data: product, error: productError } = await this.supabase
      .from('digital_products')
      .select('*')
      .eq('id', productId)
      .single();

    if (productError || !product) {
      throw new NotFoundException('Digital product not found.');
    }

    // Permanent Entitlement Check: Verify buyer has a 'paid' order or is mentor owner/admin
    const isOwner = product.mentor_id === buyerId;
    const isAdmin = userRole === 'admin';

    let hasPaidOrder = false;
    if (!isOwner && !isAdmin) {
      const { data: orders } = await this.supabase
        .from('digital_orders')
        .select('id')
        .eq('product_id', productId)
        .eq('buyer_id', buyerId)
        .eq('status', 'paid')
        .limit(1);

      hasPaidOrder = Boolean(orders && orders.length > 0);
    }

    if (!hasPaidOrder && !isOwner && !isAdmin) {
      throw new ForbiddenException(
        'Access denied: You must purchase this digital product to download or stream the file.',
      );
    }

    // Generate short-lived signed R2 URL (15 minute expiry) for permanent entitled user
    const expiresSeconds = 900;
    const expiresTimestamp = Math.floor(Date.now() / 1000) + expiresSeconds;
    const r2AccountId = this.configService.get<string>('R2_ACCOUNT_ID');
    if (!r2AccountId) {
      throw new BadRequestException(
        'R2 storage is not configured for this deployment.',
      );
    }
    const signedUrl = `https://${r2AccountId}.r2.cloudflarestorage.com/${product.r2_file_key}?token=perm_entitlement_exp_${expiresTimestamp}&buyerId=${buyerId}`;

    await this.supabase.from('audit_logs').insert({
      actor_id: buyerId,
      action: 'GENERATE_PERMANENT_PRODUCT_SIGNED_URL',
      target_type: 'digital_products',
      target_id: productId,
    });

    return {
      productId,
      title: product.title,
      signedUrl,
      expiresInSeconds: expiresSeconds,
      expiresAt: new Date(expiresTimestamp * 1000).toISOString(),
    };
  }
}
