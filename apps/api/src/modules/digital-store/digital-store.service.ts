import {
  BadRequestException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { CreateProductDto } from './dto/create-product.dto';
import { PurchaseProductDto } from './dto/purchase-product.dto';

@Injectable()
export class DigitalStoreService {
  private products: any[] = [];
  private orders: any[] = [];
  private auditLogs: any[] = [];

  constructor(private readonly configService: ConfigService) {
    // Seed default demo digital products
    this.products.push(
      {
        id: 'prod-101',
        mentorId: 'mentor-1',
        title: 'Faithful Stewardship Guidebook',
        description: 'Practical guidance for running a business with biblical integrity and generosity.',
        productType: 'book',
        priceCents: 2999, // $29.99
        currency: 'USD',
        r2FileKey: 'products/prod-101/guidebook.pdf',
        thumbnailUrl: 'https://picsum.photos/400/300?random=1',
        isPublished: true,
        createdAt: new Date().toISOString(),
      },
      {
        id: 'prod-102',
        mentorId: 'mentor-1',
        title: 'Christian Leadership Audio Teaching',
        description: 'Exclusive 3-part teaching series on leadership integrity and faithful service.',
        productType: 'sermon',
        priceCents: 1999, // $19.99
        currency: 'USD',
        r2FileKey: 'products/prod-102/sermon_series.mp3',
        thumbnailUrl: 'https://picsum.photos/400/300?random=2',
        isPublished: true,
        createdAt: new Date().toISOString(),
      },
    );
  }

  async createProduct(mentorId: string, mentorRole: string, dto: CreateProductDto) {
    if (mentorRole !== 'mentor' && mentorRole !== 'admin') {
      throw new ForbiddenException('Only mentors or admins can publish digital products.');
    }

    const product = {
      id: `prod-${Date.now()}`,
      mentorId,
      title: dto.title,
      description: dto.description || '',
      productType: dto.productType,
      priceCents: dto.priceCents,
      currency: 'USD',
      r2FileKey: dto.r2FileKey,
      thumbnailUrl: dto.thumbnailUrl || null,
      isPublished: true,
      createdAt: new Date().toISOString(),
    };

    this.products.push(product);
    return product;
  }

  async getCatalog() {
    return this.products.filter((p) => p.isPublished);
  }

  async purchaseProduct(buyerId: string, dto: PurchaseProductDto) {
    const product = this.products.find((p) => p.id === dto.productId && p.isPublished);
    if (!product) {
      throw new NotFoundException('Digital product not found or unpublished.');
    }

    // Loop 13 / Loop 15 Payment Core Split Fee Logic (10% platform fee, 90% mentor net payout)
    const platformFeeRate = 0.10;
    const platformFeeCents = Math.round(product.priceCents * platformFeeRate);
    const mentorPayoutCents = product.priceCents - platformFeeCents;

    const order = {
      id: `order-${Date.now()}`,
      productId: product.id,
      buyerId,
      mentorId: product.mentorId,
      amountCents: product.priceCents,
      platformFeeCents,
      mentorPayoutCents,
      paymentIntentId: `pi_${Date.now()}_mock`,
      status: 'paid',
      createdAt: new Date().toISOString(),
    };

    this.orders.push(order);

    this.auditLogs.push({
      id: `audit-${Date.now()}`,
      actorId: buyerId,
      action: 'PURCHASE_DIGITAL_PRODUCT',
      targetType: 'digital_orders',
      targetId: order.id,
      metadata: {
        productId: product.id,
        amountCents: product.priceCents,
        platformFeeCents,
        mentorPayoutCents,
      },
      createdAt: new Date().toISOString(),
    });

    return {
      orderId: order.id,
      productId: product.id,
      status: 'paid',
      message: '🎉 Product purchased! You now have permanent lifetime download access.',
    };
  }

  async getSignedDownloadUrl(buyerId: string, userRole: string, productId: string) {
    const product = this.products.find((p) => p.id === productId);
    if (!product) {
      throw new NotFoundException('Digital product not found.');
    }

    // Permanent Entitlement Check: Verify buyer has a 'paid' order or is mentor owner/admin
    const isOwner = product.mentorId === buyerId;
    const isAdmin = userRole === 'admin';
    const hasPaidOrder = this.orders.some(
      (o) => o.productId === productId && o.buyerId === buyerId && o.status === 'paid',
    );

    if (!hasPaidOrder && !isOwner && !isAdmin) {
      throw new ForbiddenException(
        'Access denied: You must purchase this digital product to download or stream the file.',
      );
    }

    // Generate short-lived signed R2 URL (15 minute expiry) for permanent entitled user
    const expiresSeconds = 900;
    const expiresTimestamp = Math.floor(Date.now() / 1000) + expiresSeconds;
    const r2AccountId = this.configService.get<string>('R2_ACCOUNT_ID', 'r2-demo-account');
    const signedUrl = `https://${r2AccountId}.r2.cloudflarestorage.com/${product.r2FileKey}?token=perm_entitlement_exp_${expiresTimestamp}&buyerId=${buyerId}`;

    this.auditLogs.push({
      id: `audit-${Date.now()}`,
      actorId: buyerId,
      action: 'GENERATE_PERMANENT_PRODUCT_SIGNED_URL',
      targetType: 'digital_products',
      targetId: productId,
      createdAt: new Date().toISOString(),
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
