import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import * as crypto from 'crypto';
import {
  PaymentProvider,
  CreateIntentOptions,
  PaymentIntentResult,
  WebhookEvent,
} from '../interfaces/payment-provider.interface';

const WEBHOOK_TOLERANCE_SECONDS = 300;

@Injectable()
export class StripePaymentAdapter implements PaymentProvider {
  readonly providerName = 'stripe';
  private readonly logger = new Logger(StripePaymentAdapter.name);
  private readonly webhookSecret: string;

  constructor(private readonly configService: ConfigService) {
    this.webhookSecret = this.configService.get<string>('STRIPE_WEBHOOK_SECRET', '');
  }

  async createIntent(options: CreateIntentOptions): Promise<PaymentIntentResult> {
    this.logger.log(`[Stripe] Creating PaymentIntent for ${options.paymentId} (${options.amountCents} ${options.currency})`);

    const secretKey = this.configService.get<string>('STRIPE_SECRET_KEY', '');
    if (!secretKey) {
      throw new Error('STRIPE_SECRET_KEY is not configured for this deployment.');
    }

    // Live Stripe API integration is not yet wired; refuse to fabricate payment intents.
    throw new Error('Stripe live payment integration is not yet configured.');
  }

  verifyWebhookSignature(headers: Record<string, any>, rawBody: string | Buffer | any): boolean {
    if (!this.webhookSecret) {
      this.logger.error('STRIPE_WEBHOOK_SECRET is not configured; rejecting all Stripe webhooks.');
      return false;
    }

    const signatureHeader = headers['stripe-signature'];
    if (!signatureHeader || typeof signatureHeader !== 'string') return false;

    const parts = signatureHeader.split(',').reduce<Record<string, string[]>>((acc, part) => {
      const [key, value] = part.split('=');
      if (!key || !value) return acc;
      (acc[key.trim()] ||= []).push(value.trim());
      return acc;
    }, {});

    const timestamp = parts['t']?.[0];
    const signatures = parts['v1'];
    if (!timestamp || !signatures?.length) return false;

    // Replay protection: reject events older than the tolerance window.
    const timestampAge = Math.floor(Date.now() / 1000) - Number(timestamp);
    if (!Number.isFinite(timestampAge) || Math.abs(timestampAge) > WEBHOOK_TOLERANCE_SECONDS) {
      this.logger.warn(`Stripe webhook timestamp outside tolerance window (age=${timestampAge}s)`);
      return false;
    }

    const rawPayload =
      typeof rawBody === 'string'
        ? rawBody
        : Buffer.isBuffer(rawBody)
          ? rawBody.toString('utf8')
          : JSON.stringify(rawBody ?? '');

    const expected = crypto
      .createHmac('sha256', this.webhookSecret)
      .update(`${timestamp}.${rawPayload}`, 'utf8')
      .digest('hex');

    const expectedBuf = Buffer.from(expected, 'utf8');

    // Timing-safe comparison against every provided v1 signature.
    return signatures.some((sig) => {
      const sigBuf = Buffer.from(sig, 'utf8');
      if (sigBuf.length !== expectedBuf.length) return false;
      return crypto.timingSafeEqual(sigBuf, expectedBuf);
    });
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
