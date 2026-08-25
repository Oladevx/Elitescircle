import { Test } from '@nestjs/testing';
import { ConfigService } from '@nestjs/config';
import { BadRequestException } from '@nestjs/common';
import { PaymentsService } from './payments.service';
import { PaymentProviderFactory } from './services/payment-provider-factory.service';

jest.mock('@supabase/supabase-js', () => ({
  createClient: jest.fn(() => ({})),
}));

type RpcCall = { fn: string; args: Record<string, unknown> };

interface WebhookEventShape {
  eventType: 'payment_succeeded' | 'payment_failed' | 'refund_created';
  providerTxId: string;
  amountCents: number;
  currency: string;
}

const makeHarness = () => {
  const rpcCalls: RpcCall[] = [];
  let paymentRow: Record<string, any> | null;
  let updatedStatuses: Array<string | null> = [];
  const adapterEvent: WebhookEventShape = {
    eventType: 'payment_succeeded',
    providerTxId: 'tx_1',
    amountCents: 5000,
    currency: 'USD',
  };
  let signatureValid = true;

  const supabaseStub = {
    from: jest.fn((table: string) => {
      if (table !== 'payments') {
        return { select: () => ({ eq: () => ({ single: async () => ({ data: null }) }) }) };
      }
      return {
        select: () => ({
          eq: () => ({
            single: async () => ({ data: paymentRow, error: null }),
          }),
        }),
        update: (patch: Record<string, any>) => ({
          eq: async () => {
            updatedStatuses.push(patch.status ?? null);
            return { error: null };
          },
        }),
      };
    }),
    rpc: jest.fn(async (fn: string, args: Record<string, unknown>) => {
      rpcCalls.push({ fn, args });
      return { data: {}, error: null };
    }),
  };

  const factory = {
    getAdapterByName: jest.fn(() => ({
      providerName: 'paystack',
      verifyWebhookSignature: jest.fn(() => signatureValid),
      parseWebhookEvent: jest.fn(() => ({ ...adapterEvent })),
    })),
  };

  return {
    setPaymentRow: (row: Record<string, any> | null) => {
      paymentRow = row;
    },
    setEvent: (patch: Partial<WebhookEventShape>) => Object.assign(adapterEvent, patch),
    setSignatureValid: (valid: boolean) => {
      signatureValid = valid;
    },
    build: async () => {
      const moduleRef = await Test.createTestingModule({
        providers: [
          PaymentsService,
          { provide: ConfigService, useValue: { get: () => 'https://supabase.test' } },
          { provide: PaymentProviderFactory, useValue: factory },
        ],
      }).compile();
      const service = moduleRef.get(PaymentsService);
      (service as any).supabase = supabaseStub;
      return service;
    },
    rpcCalls,
    updatedStatuses,
  };
};

describe('PaymentsService.handleWebhook — security behavior', () => {
  it('throws BadRequestException and runs nothing when the signature fails', async () => {
    const h = makeHarness();
    h.setSignatureValid(false);
    h.setPaymentRow({ id: 'p1', status: 'pending', amount_cents: 5000, currency: 'USD' });
    const service = await h.build();

    await expect(service.handleWebhook('paystack', {}, '{}')).rejects.toThrow(BadRequestException);
    expect(h.rpcCalls).toHaveLength(0);
  });

  it('is idempotent for duplicate refund events (no double revocation)', async () => {
    const h = makeHarness();
    h.setEvent({ eventType: 'refund_created' });
    h.setPaymentRow({ id: 'p1', status: 'refunded', amount_cents: 5000, currency: 'USD' });
    const service = await h.build();

    const res = await service.handleWebhook('paystack', {}, '{}');
    expect(res.isDuplicate).toBe(true);
    expect(h.rpcCalls.filter((c) => c.fn === 'revoke_refunded_enrollment_atomic')).toHaveLength(0);
  });

  it('is idempotent for duplicate failure events', async () => {
    const h = makeHarness();
    h.setEvent({ eventType: 'payment_failed' });
    h.setPaymentRow({ id: 'p1', status: 'failed', amount_cents: 5000, currency: 'USD' });
    const service = await h.build();

    const res = await service.handleWebhook('paystack', {}, '{}');
    expect(res.isDuplicate).toBe(true);
    expect(h.updatedStatuses).toHaveLength(0);
  });

  it('finalizes enrollment exactly once for a fresh succeeded event', async () => {
    const h = makeHarness();
    h.setPaymentRow({ id: 'p2', status: 'pending', amount_cents: 5000, currency: 'USD' });
    const service = await h.build();

    const res = await service.handleWebhook('paystack', {}, '{}');
    expect(res.isDuplicate).toBeUndefined();
    expect(h.rpcCalls.map((c) => c.fn)).toEqual(['finalize_paid_enrollment_atomic']);
  });

  it('refuses to finalize when the webhook amount does not match the stored amount', async () => {
    const h = makeHarness();
    h.setEvent({ amountCents: 100 }); // forged / underpaid
    h.setPaymentRow({ id: 'p3', status: 'pending', amount_cents: 5000, currency: 'USD' });
    const service = await h.build();

    const res = await service.handleWebhook('paystack', {}, '{}');

    expect(res.received).toBe(true);
    expect(h.rpcCalls.filter((c) => c.fn === 'finalize_paid_enrollment_atomic')).toHaveLength(0);
    expect(h.updatedStatuses).toContain('failed');
  });

  it('marks a fresh payment_failed event without running enrollment RPCs', async () => {
    const h = makeHarness();
    h.setEvent({ eventType: 'payment_failed' });
    h.setPaymentRow({ id: 'p4', status: 'pending', amount_cents: 5000, currency: 'USD' });
    const service = await h.build();

    await service.handleWebhook('paystack', {}, '{}');
    expect(h.rpcCalls).toHaveLength(0);
    expect(h.updatedStatuses).toContain('failed');
  });
});
