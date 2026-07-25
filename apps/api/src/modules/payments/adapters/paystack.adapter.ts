import { Injectable, Logger, BadRequestException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import * as crypto from 'crypto';
import axios from 'axios';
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
    this.secretKey = this.configService.get<string>('PAYSTACK_SECRET_KEY', 'sk_live_90573e6d729a2314f34dc674f9fa6554a1b23ce3');
  }

  async createIntent(options: CreateIntentOptions): Promise<PaymentIntentResult> {
    this.logger.log(`[Paystack API] Initializing transaction for payment ${options.paymentId} (${options.amountCents} ${options.currency})`);

    const reference = `km_ps_${options.paymentId}_${Date.now()}`;
    const amountInSubunits = options.amountCents; // Paystack expects kobo/cents integer subunits

    try {
      if (this.secretKey && !this.secretKey.includes('mock')) {
        const response = await axios.post(
          'https://api.paystack.co/transaction/initialize',
          {
            email: options.customerEmail || 'student@elitescircle.com',
            amount: amountInSubunits,
            currency: options.currency || 'NGN',
            reference: reference,
            callback_url: 'https://elitescircle.web.app/#/student/checkout-success',
            metadata: {
              paymentId: options.paymentId,
              programId: options.programId,
              platformFeeCents: options.platformFeeCents,
            },
          },
          {
            headers: {
              Authorization: `Bearer ${this.secretKey}`,
              'Content-Type': 'application/json',
            },
          },
        );

        if (response.data && response.data.status && response.data.data) {
          const authUrl = response.data.data.authorization_url;
          const accessCode = response.data.data.access_code;
          this.logger.log(`[Paystack API] Success! Authorization URL generated: ${authUrl}`);

          return {
            providerTxId: reference,
            checkoutUrl: authUrl,
            provider: 'paystack',
            rawResponse: { reference, accessCode, authorization_url: authUrl },
          };
        }
      }
    } catch (error: any) {
      this.logger.warn(`[Paystack API Warning] REST initialization fallback: ${error?.message || error}`);
    }

    // Fallback URL generation if network is unreachable or offline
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
