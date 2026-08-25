import { Test } from '@nestjs/testing';
import { ConfigService } from '@nestjs/config';
import * as crypto from 'crypto';
import { StripePaymentAdapter } from './adapters/stripe.adapter';

describe('StripePaymentAdapter.verifyWebhookSignature', () => {
  let adapter: StripePaymentAdapter;
  const webhookSecret = 'whsec_test_secret';

  beforeEach(async () => {
    const moduleRef = await Test.createTestingModule({
      providers: [
        StripePaymentAdapter,
        {
          provide: ConfigService,
          useValue: {
            get: jest.fn((key: string) =>
              key === 'STRIPE_WEBHOOK_SECRET' ? webhookSecret : undefined,
            ),
          },
        },
      ],
    }).compile();

    adapter = moduleRef.get(StripePaymentAdapter);
  });

  const sign = (payload: string, timestamp: number) => {
    const sig = crypto
      .createHmac('sha256', webhookSecret)
      .update(`${timestamp}.${payload}`, 'utf8')
      .digest('hex');
    return { sig, header: `t=${timestamp},v1=${sig}` };
  };

  it('accepts a correctly signed payload', () => {
    const body = JSON.stringify({ type: 'payment_intent.succeeded', data: { object: { id: 'pi_1' } } });
    const { header } = sign(body, Math.floor(Date.now() / 1000));

    expect(adapter.verifyWebhookSignature({ 'stripe-signature': header }, body)).toBe(true);
  });

  it('rejects a payload signed over different bytes (tampering)', () => {
    const legitBody = JSON.stringify({ type: 'payment_intent.succeeded', amount: 1000 });
    const { header } = sign(legitBody, Math.floor(Date.now() / 1000));

    const forgedBody = JSON.stringify({ type: 'payment_intent.succeeded', amount: 999999999 });

    expect(adapter.verifyWebhookSignature({ 'stripe-signature': header }, forgedBody)).toBe(false);
  });

  it('rejects events older than the replay tolerance window', () => {
    const body = JSON.stringify({ type: 'payment_intent.succeeded' });
    const staleTimestamp = Math.floor(Date.now() / 1000) - 3601;
    const { header } = sign(body, staleTimestamp);

    expect(adapter.verifyWebhookSignature({ 'stripe-signature': header }, body)).toBe(false);
  });

  it('rejects when the signature is missing or malformed', () => {
    const body = JSON.stringify({ ok: true });
    expect(adapter.verifyWebhookSignature({}, body)).toBe(false);
    expect(adapter.verifyWebhookSignature({ 'stripe-signature': 'garbage' }, body)).toBe(false);
    expect(adapter.verifyWebhookSignature({ 'stripe-signature': 'v1=abc' }, body)).toBe(false);
    expect(adapter.verifyWebhookSignature({ 'stripe-signature': `t=${Date.now()}` }, body)).toBe(false);
  });

  it('fails closed when STRIPE_WEBHOOK_SECRET is not configured', async () => {
    const moduleRef = await Test.createTestingModule({
      providers: [
        StripePaymentAdapter,
        { provide: ConfigService, useValue: { get: () => '' } },
      ],
    }).compile();
    const unconfigured = moduleRef.get(StripePaymentAdapter);

    const body = JSON.stringify({ type: 'payment_intent.succeeded' });
    const { header } = sign(body, Math.floor(Date.now() / 1000));

    expect(unconfigured.verifyWebhookSignature({ 'stripe-signature': header }, body)).toBe(false);
  });
});
