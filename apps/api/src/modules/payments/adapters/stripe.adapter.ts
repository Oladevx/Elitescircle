import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import {
  PaymentProvider,
  CreateIntentOptions,
  PaymentIntentResult,
  WebhookEvent,
} from '../interfaces/payment-provider.interface';

@Injectable()
export class StripePaymentAdapter implements PaymentProvider {
  readonly providerName = 'stripe';
  private readonly logger = new Logger(StripePaymentAdapter.name);

  constructor(private readonly configService: ConfigService) {}

  async createIntent(options: CreateIntentOptions): Promise<PaymentIntentResult> {
    this.logger.log(`[Stripe] Creating PaymentIntent for ${options.paymentId} (${options.amountCents} ${options.currency})`);

    const secretKey = this.configService.get<string>('STRIPE_SECRET_KEY', '');
    if (!secretKey) {
      throw new Error('STRIPE_SECRET_KEY is not configured for this deployment.');
    }

    // Live Stripe API integration is not yet wired; refuse to fabricate payment intents.
    throw new Error('Stripe live payment integration is not yet configured.');
  }

  verifyWebhookSignature(headers: Record<string, any>, rawBody: any): boolean {
    const signature = headers['stripe-signature'];
    return Boolean(signature);
  }

  parseWebhookEvent(body: any): WebhookEvent {
    const type = body.type;
    const data = body.data?.object || {};

    let eventType: 'payment_succeeded' | 'payment_failed' | 'refund_created' = 'payment_failed';
    if (type === 'payment_intent.succeeded') {
      eventType = 'payment_succeeded';
    } else if (type === 'charge.refunded') {
      eventType = 'refund_created';
    }

    return {
      eventType,
      providerTxId: data.id,
      amountCents: data.amount || 0,
      currency: data.currency ? data.currency.toUpperCase() : 'USD',
      payload: body,
    };
  }
}
