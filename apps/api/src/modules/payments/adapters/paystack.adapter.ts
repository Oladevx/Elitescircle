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
export class PaystackPaymentAdapter implements PaymentProvider {
  readonly providerName = 'paystack';
  private readonly logger = new Logger(PaystackPaymentAdapter.name);
  private readonly secretKey: string;

  constructor(private readonly configService: ConfigService) {
    this.secretKey = this.configService.get<string>('PAYSTACK_SECRET_KEY', '');
  }

  async createIntent(options: CreateIntentOptions): Promise<PaymentIntentResult> {
    this.logger.log(`[Paystack API] Initializing transaction for payment ${options.paymentId} (${options.amountCents} ${options.currency})`);

    const reference = `km_ps_${options.paymentId}_${Date.now()}`;

    if (!this.secretKey) {
      throw new Error('PAYSTACK_SECRET_KEY is not configured for this deployment.');
    }
    if (!options.userEmail) {
      throw new Error('A customer email is required to initialize a Paystack transaction.');
    }

    try {
      const response = await fetch('https://api.paystack.co/transaction/initialize', {
        method: 'POST',
        headers: {
          Authorization: `Bearer ${this.secretKey}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          email: options.userEmail,
          amount: options.amountCents,
          currency: options.currency || 'NGN',
          reference: reference,
          callback_url: options.callbackUrl || 'https://elitescircle.web.app/#/student/checkout-success',
          metadata: options.metadata || { paymentId: options.paymentId },
        }),
      });

      const resData: any = await response.json();

      if (resData && resData.status && resData.data) {
        const authUrl = resData.data.authorization_url;
        const accessCode = resData.data.access_code;
        this.logger.log(`[Paystack API] Success! Authorization URL generated: ${authUrl}`);

        return {
          providerTxId: reference,
          checkoutUrl: authUrl,
          provider: 'paystack',
          rawResponse: { reference, accessCode, authorization_url: authUrl },
        };
      }

      throw new Error(`Paystack initialization failed: ${resData?.message || 'Unknown provider error'}`);
    } catch (error: any) {
      this.logger.warn(`[Paystack API] Initialization error: ${error?.message || error}`);
      throw new Error(`Paystack live payment integration failed: ${error?.message || error}`);
    }
  }

  verifyWebhookSignature(headers: Record<string, any>, rawBody: string | Buffer | any): boolean {
    const signature = headers['x-paystack-signature'];
    if (!signature || !this.secretKey) return false;
    if (typeof signature !== 'string') return false;

    // Paystack signs the exact bytes it sent. Only accept a real raw body —
    // re-serializing parsed JSON can change key order/whitespace and break the hash.
    if (typeof rawBody !== 'string' && !Buffer.isBuffer(rawBody)) {
      this.logger.warn('Paystack webhook verification called without a raw request body.');
      return false;
    }

    const payload = Buffer.isBuffer(rawBody) ? rawBody.toString('utf8') : rawBody;

    const hash = crypto
      .createHmac('sha512', this.secretKey)
      .update(payload, 'utf8')
      .digest('hex');

    const expectedBuf = Buffer.from(hash, 'utf8');
    const sigBuf = Buffer.from(signature, 'utf8');
    if (sigBuf.length !== expectedBuf.length) return false;

    return crypto.timingSafeEqual(sigBuf, expectedBuf);
  }

  parseWebhookEvent(body: any): WebhookEvent {
    const event = body.event;
    const data = body.data || {};

    let eventType: 'payment_succeeded' | 'payment_failed' | 'refund_created' = 'payment_failed';
    if (event === 'charge.success') {
      eventType = 'payment_succeeded';
    }

    return {
      eventType,
      providerTxId: data.reference || data.id,
      amountCents: data.amount || 0,
      currency: data.currency || 'NGN',
      payload: body,
    };
  }
}
