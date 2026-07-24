import { Injectable, Logger, BadRequestException } from '@nestjs/common';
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
    this.secretKey = this.configService.get<string>('PAYSTACK_SECRET_KEY', 'sk_test_mock_paystack');
  }

  async createIntent(options: CreateIntentOptions): Promise<PaymentIntentResult> {
    this.logger.log(`[Paystack] Creating transaction intent for ${options.paymentId} (${options.amountCents} ${options.currency})`);

    // Standard Paystack authorization payload (in sandbox/production calls https://api.paystack.co/transaction/initialize)
    const reference = `km_ps_${options.paymentId}_${Date.now()}`;
    const checkoutUrl = `https://checkout.paystack.com/${reference}`;

    return {
      providerTxId: reference,
      checkoutUrl: checkoutUrl,
      provider: 'paystack',
      rawResponse: { reference, authorization_url: checkoutUrl },
    };
  }

  verifyWebhookSignature(headers: Record<string, any>, rawBody: any): boolean {
    const signature = headers['x-paystack-signature'];
    if (!signature) return false;

    const hash = crypto
      .createHmac('sha512', this.secretKey)
      .update(typeof rawBody === 'string' ? rawBody : JSON.stringify(rawBody))
      .digest('hex');

    return hash === signature;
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
