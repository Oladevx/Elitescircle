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
    this.logger.log(`[Stripe] Creating Checkout Session for ${options.paymentId} (${options.amountCents} ${options.currency})`);

    const secretKey = this.configService.get<string>('STRIPE_SECRET_KEY', '');
    if (!secretKey) {
      throw new Error('STRIPE_SECRET_KEY is not configured for this deployment.');
    }
    if (!options.userEmail) {
      throw new Error('A customer email is required to create a Stripe Checkout Session.');
    }

    const reference = `km_st_${options.paymentId}_${Date.now()}`;

    // Hosted Checkout Session — form-encoded REST call, no SDK needed.
    const params = new URLSearchParams();
    params.set('mode', 'payment');
    params.set('customer_email', options.userEmail);
    params.set('client_reference_id', options.paymentId);
    params.set('success_url', options.callbackUrl || 'https://elitescircle.web.app/#/student/checkout-success');
    params.set('cancel_url', options.callbackUrl ? `${options.callbackUrl}?cancelled=1` : 'https://elitescircle.web.app/#/student/checkout-cancelled');
    params.set('metadata[paymentId]', options.paymentId);
    params.set('metadata[reference]', reference);
    params.set('line_items[0][quantity]', '1');
    params.set('line_items[0][price_data][currency]', (options.currency || 'USD').toLowerCase());
    params.set('line_items[0][price_data][unit_amount]', String(options.amountCents));
    params.set('line_items[0][price_data][product_data][name]', options.metadata?.description || 'ElitesCircle Enrollment');

    try {
      const response = await fetch('https://api.stripe.com/v1/checkout/sessions', {
        method: 'POST',
        headers: {
          Authorization: `Bearer ${secretKey}`,
          'Content-Type': 'application/x-www-form-urlencoded',
          'Idempotency-Key': options.idempotencyKey || reference,
        },
        body: params.toString(),
      });

      const session: any = await response.json();

      if (response.ok && session?.id && session?.url) {
        this.logger.log(`[Stripe] Checkout Session created: ${session.id}`);
        return {
          providerTxId: session.id,
          checkoutUrl: session.url,
          provider: 'stripe',
          rawResponse: { sessionId: session.id, url: session.url, reference },
        };
      }

      throw new Error(`Stripe session creation failed: ${session?.error?.message || 'Unknown provider error'}`);
    } catch (error: any) {
      this.logger.warn(`[Stripe] Initialization error: ${error?.message || error}`);
      throw new Error(`Stripe live payment integration failed: ${error?.message || error}`);
    }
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
          : (() => {
              throw new Error('Stripe webhook verification requires the raw request body (string or Buffer).');
            })();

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
    if (type === 'payment_intent.succeeded' || type === 'checkout.session.completed') {
      eventType = 'payment_succeeded';
    } else if (type === 'checkout.session.expired') {
      eventType = 'payment_failed';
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
