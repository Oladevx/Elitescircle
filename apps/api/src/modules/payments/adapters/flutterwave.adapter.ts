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

    // Live Flutterwave API integration is not yet wired; refuse to fabricate checkout links.
    throw new Error('Flutterwave live payment integration is not yet configured.');
  }

  verifyWebhookSignature(headers: Record<string, any>, rawBody: any): boolean {
    const signature = headers['verif-hash'];
    if (!signature || typeof signature !== 'string' || !this.secretHash) return false;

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
