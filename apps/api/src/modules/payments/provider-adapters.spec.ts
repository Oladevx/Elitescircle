import { Test } from '@nestjs/testing';
import { ConfigService } from '@nestjs/config';
import * as crypto from 'crypto';
import { PaystackPaymentAdapter } from './adapters/paystack.adapter';
import { FlutterwavePaymentAdapter } from './adapters/flutterwave.adapter';

describe('PaystackPaymentAdapter.verifyWebhookSignature', () => {
  let adapter: PaystackPaymentAdapter;
  const secretKey = 'sk_test_paystack';

  beforeEach(async () => {
    const moduleRef = await Test.createTestingModule({
      providers: [
        PaystackPaymentAdapter,
        {
          provide: ConfigService,
          useValue: { get: jest.fn((k: string) => (k === 'PAYSTACK_SECRET_KEY' ? secretKey : undefined)) },
        },
      ],
    }).compile();
    adapter = moduleRef.get(PaystackPaymentAdapter);
  });

  it('accepts a valid HMAC-SHA512 computed over the raw body bytes', () => {
    const rawBody = '{"event":"charge.success","data":{"reference":"km_ps_1"}}';
    const sig = crypto.createHmac('sha512', secretKey).update(rawBody, 'utf8').digest('hex');

    expect(
      adapter.verifyWebhookSignature({ 'x-paystack-signature': sig }, Buffer.from(rawBody)),
    ).toBe(true);
    expect(
      adapter.verifyWebhookSignature({ 'x-paystack-signature': sig }, rawBody),
    ).toBe(true);
  });

  it('rejects signatures computed over different bytes', () => {
    const rawBody = '{"event":"charge.success","data":{"reference":"km_ps_1"}}';
    const sig = crypto.createHmac('sha512', secretKey).update(rawBody, 'utf8').digest('hex');

    // Attacker modifies the amount but replays the original signature.
    const tampered = '{"event":"charge.success","data":{"reference":"km_ps_999"}}';
    expect(
      adapter.verifyWebhookSignature({ 'x-paystack-signature': sig }, tampered),
    ).toBe(false);
  });

  it('rejects parsed-object bodies — verification requires raw bytes', () => {
    expect(
      adapter.verifyWebhookSignature(
        { 'x-paystack-signature': 'whatever' },
        { event: 'charge.success' },
      ),
    ).toBe(false);
  });

  it('rejects missing signature or unconfigured secret', async () => {
    expect(adapter.verifyWebhookSignature({}, '{}')).toBe(false);

    const moduleRef = await Test.createTestingModule({
      providers: [
        PaystackPaymentAdapter,
        { provide: ConfigService, useValue: { get: () => '' } },
      ],
    }).compile();
    const unconfigured = moduleRef.get(PaystackPaymentAdapter);
    expect(unconfigured.verifyWebhookSignature({ 'x-paystack-signature': 'a' }, '{}')).toBe(false);
  });
});

describe('FlutterwavePaymentAdapter.verifyWebhookSignature', () => {
  let adapter: FlutterwavePaymentAdapter;
  const secretHash = 'flw_hash_secret';

  beforeEach(async () => {
    const moduleRef = await Test.createTestingModule({
      providers: [
        FlutterwavePaymentAdapter,
        {
          provide: ConfigService,
          useValue: { get: jest.fn((k: string) => (k === 'FLUTTERWAVE_SECRET_HASH' ? secretHash : undefined)) },
        },
      ],
    }).compile();
    adapter = moduleRef.get(FlutterwavePaymentAdapter);
  });

  it('accepts the correct verif-hash and rejects wrong values', () => {
    expect(adapter.verifyWebhookSignature({ 'verif-hash': secretHash }, {})).toBe(true);
    expect(adapter.verifyWebhookSignature({ 'verif-hash': 'wrong' }, {})).toBe(false);
    expect(adapter.verifyWebhookSignature({}, {})).toBe(false);
  });
});
