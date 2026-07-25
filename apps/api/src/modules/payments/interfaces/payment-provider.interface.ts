export interface CreateIntentOptions {
  paymentId: string;
  amountCents: number;
  currency: string;
  userEmail: string;
  userName?: string;
  idempotencyKey: string;
  callbackUrl?: string;
  metadata?: Record<string, any>;
}

export interface PaymentIntentResult {
  providerTxId: string;
  checkoutUrl?: string;
  clientSecret?: string;
  provider: 'paystack' | 'flutterwave' | 'stripe';
  rawResponse?: any;
}

export interface WebhookEvent {
  eventType: 'payment_succeeded' | 'payment_failed' | 'refund_created';
  paymentId?: string;
  providerTxId: string;
  amountCents: number;
  currency: string;
  payload: any;
}

export interface PaymentProvider {
  readonly providerName: 'paystack' | 'flutterwave' | 'stripe';

  createIntent(options: CreateIntentOptions): Promise<PaymentIntentResult>;

  verifyWebhookSignature(headers: Record<string, any>, rawBody: any): boolean;

  parseWebhookEvent(body: any): WebhookEvent;
}
