import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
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
    this.secretHash = this.configService.get<string>('FLUTTERWAVE_SECRET_HASH', 'flw_secret_hash_mock');
  }

  async createIntent(options: CreateIntentOptions): Promise<PaymentIntentResult> {
    this.logger.log(`[Flutterwave] Creating checkout intent for ${options.paymentId} (${options.amountCents} ${options.currency})`);

    const txRef = `km_flw_${options.paymentId}_${Date.now()}`;
    const checkoutUrl = `https://checkout.flutterwave.com/v3/hosted/pay/${txRef}`;

    return {
      providerTxId: txRef,
      checkoutUrl: checkoutUrl,
      provider: 'flutterwave',
      rawResponse: { tx_ref: txRef, link: checkoutUrl },
    };
  }

  verifyWebhookSignature(headers: Record<string, any>, rawBody: any): boolean {
    const signature = headers['verif-hash'];
    return signature === this.secretHash;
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
