import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import * as crypto from 'crypto';
import {
  PaymentProvider,
  CreateIntentOptions,
  PaymentIntentResult,
  WebhookEvent,
} from '../interfaces/payment-provider.interface';

@Injectable()
export class FlutterwavePaymentAdapter implements PaymentProvider {
  readonly providerName = 'flutterwave';
  private readonly logger = new Logger(FlutterwavePaymentAdapter.name);
  private readonly secretHash: string;

  constructor(private readonly configService: ConfigService) {
    this.secretHash = this.configService.get<string>('FLUTTERWAVE_SECRET_HASH', '');
  }

  async createIntent(options: CreateIntentOptions): Promise<PaymentIntentResult> {
    this.logger.log(`[Flutterwave] Creating checkout intent for ${options.paymentId} (${options.amountCents} ${options.currency})`);

    if (!this.secretHash) {
      throw new Error('FLUTTERWAVE_SECRET_HASH is not configured for this deployment.');
    }

    const secretKey = this.configService.get<string>('FLUTTERWAVE_SECRET_KEY', '');
    if (!secretKey) {
      throw new Error('FLUTTERWAVE_SECRET_KEY is not configured for this deployment.');
    }
    if (!options.userEmail) {
      throw new Error('A customer email is required to create a Flutterwave payment link.');
    }

    const reference = `km_fw_${options.paymentId}_${Date.now()}`;

    try {
      const response = await fetch('https://api.flutterwave.com/v3/payments', {
        method: 'POST',
        headers: {
          Authorization: `Bearer ${secretKey}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          tx_ref: reference,
          amount: options.amountCents / 100,
          currency: options.currency || 'USD',
          redirect_url: options.callbackUrl || 'https://elitescircle.web.app/#/student/checkout-success',
          customer: {
            email: options.userEmail,
            name: options.userName,
          },
          customizations: {
            description: options.metadata?.description || 'ElitesCircle Enrollment',
          },
          meta: options.metadata || { paymentId: options.paymentId },
        }),
      });

      const resData: any = await response.json();

      if (resData?.status === 'success' && resData?.data?.link) {
        this.logger.log(`[Flutterwave] Checkout link created for ${options.paymentId}`);
        return {
          providerTxId: reference,
          checkoutUrl: resData.data.link,
          provider: 'flutterwave',
          rawResponse: { reference, link: resData.data.link },
        };
      }

      throw new Error(`Flutterwave initialization failed: ${resData?.message || 'Unknown provider error'}`);
    } catch (error: any) {
      this.logger.warn(`[Flutterwave] Initialization error: ${error?.message || error}`);
      throw new Error(`Flutterwave live payment integration failed: ${error?.message || error}`);
    }
  }

  verifyWebhookSignature(headers: Record<string, any>, rawBody: any): boolean {
    const signature = headers['verif-hash'];
    if (!signature || typeof signature !== 'string' || !this.secretHash) return false;

    // Replay protection: when the sender includes a request timestamp, require
    // it to be within a 5-minute window. Log when absent so delivery issues
    // are visible; signature remains the primary authenticator.
    // NOTE: persist processed event-id/tx-ref in `webhook_events` (best-effort
    // insert, ignore duplicate) for full idempotent replay protection.
    const tsRaw =
      headers['x-request-timestamp'] ?? headers['x-fw-timestamp'] ?? headers['timestamp'];
    if (tsRaw !== undefined && tsRaw !== null && String(tsRaw).trim() !== '') {
      const raw = String(tsRaw).trim();
      // Accept seconds or milliseconds.
      const tsMillis = raw.length > 10 ? Number(raw.slice(0, 13)) : Number(raw) * 1000;
      if (!Number.isFinite(tsMillis) || Math.abs(Date.now() - tsMillis) > 5 * 60 * 1000) {
        this.logger.warn(`Flutterwave webhook timestamp outside 5min window (ts=${raw})`);
        return false;
      }
    } else {
      this.logger.warn('Flutterwave webhook arrived without x-request-timestamp; skipping timestamp replay check.');
    }

    const expectedBuf = Buffer.from(this.secretHash, 'utf8');
    const sigBuf = Buffer.from(signature, 'utf8');
    if (sigBuf.length !== expectedBuf.length) return false;

    return crypto.timingSafeEqual(sigBuf, expectedBuf);
  }

  parseWebhookEvent(body: any): WebhookEvent {
    const event = body.event;
    const data = body.data || {};

    let eventType: 'payment_succeeded' | 'payment_failed' | 'refund_created' = 'payment_failed';
    if (event === 'charge.completed' && data.status === 'successful') {
      eventType = 'payment_succeeded';
    }

    return {
      eventType,
      providerTxId: data.tx_ref || data.id,
      amountCents: (data.amount || 0) * 100,
      currency: data.currency || 'USD',
      payload: body,
    };
  }
}
