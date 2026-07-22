import { Injectable, BadRequestException, InternalServerErrorException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';

export interface InitializePaymentDto {
  userId: string;
  programId: string;
  currency?: string;
  provider?: 'stripe' | 'flutterwave' | 'paystack';
}

@Injectable()
export class PaymentsService {
  private supabase: SupabaseClient;
  private platformFeePercentage = 0.10; // 10% platform cut

  constructor(private configService: ConfigService) {
    const url = this.configService.get<string>('SUPABASE_URL') || 'https://placeholder.supabase.co';
    const serviceKey = this.configService.get<string>('SUPABASE_SERVICE_ROLE_KEY') || 'placeholder-service-key';
    this.supabase = createClient(url, serviceKey);
  }

  // Dynamic Provider Selection Matrix
  selectProviderForCurrency(currency: string, requestedProvider?: string): 'stripe' | 'flutterwave' | 'paystack' {
    if (requestedProvider) return requestedProvider as any;

    const curr = currency.toUpperCase();
    if (['NGN', 'GHS', 'KES', 'ZAR'].includes(curr)) {
      return 'paystack';
    } else if (['XOF', 'XAF', 'RWF', 'UGX'].includes(curr)) {
      return 'flutterwave';
    } else {
      return 'stripe';
    }
  }

  async initializePayment(dto: InitializePaymentDto) {
    // 1. Fetch Program Details
    const { data: program, error: progErr } = await this.supabase
      .from('mentorship_programs')
      .select('id, title, price, currency, status, max_students, enrolled_count')
      .eq('id', dto.programId)
      .single();

    if (progErr || !program) {
      throw new BadRequestException('Invalid program ID');
    }

    if (program.status !== 'published') {
      throw new BadRequestException('Program is not open for enrollment');
    }

    if (program.max_students > 0 && program.enrolled_count >= program.max_students) {
      throw new BadRequestException('Cohort capacity reached');
    }

    const currency = dto.currency || program.currency || 'USD';
    const amount = program.price;
    const provider = this.selectProviderForCurrency(currency, dto.provider);
    
    // Fee Calculations
    const platformFee = Math.round((amount * this.platformFeePercentage) * 100) / 100;
    const mentorNet = Math.round((amount - platformFee) * 100) / 100;

    const idempotencyKey = `tx_${dto.userId}_${dto.programId}_${Date.now()}`;
    const providerTxId = `ref_${provider}_${Date.now()}_${Math.random().toString(36).substring(7)}`;

    // 2. Insert Pending Payment Transaction in DB via Service Role
    const { data: tx, error: txErr } = await this.supabase
      .from('payment_transactions')
      .insert({
        user_id: dto.userId,
        program_id: dto.programId,
        provider,
        provider_tx_id: providerTxId,
        amount,
        currency,
        platform_fee_amount: platformFee,
        mentor_amount: mentorNet,
        status: 'pending',
        idempotency_key: idempotencyKey,
        metadata: { title: program.title },
      })
      .select()
      .single();

    if (txErr) {
      throw new InternalServerErrorException(`Failed to create transaction record: ${txErr.message}`);
    }

    // 3. Return Mock Gateway Response (Stripe PaymentIntent client_secret or Paystack authorization URL)
    return {
      transactionId: tx.id,
      provider,
      providerTxId,
      amount,
      currency,
      platformFee,
      mentorNet,
      checkoutUrl: `https://checkout.kingdommentor.org/pay/${provider}/${providerTxId}`,
      clientSecret: provider === 'stripe' ? `pi_mock_secret_${providerTxId}` : null,
    };
  }

  // Handle Webhooks with Idempotency Guard
  async processWebhook(provider: string, eventId: string, eventType: string, payload: any) {
    // 1. Check if event was already processed
    const { data: existingLog } = await this.supabase
      .from('webhook_event_logs')
      .select('processed')
      .eq('event_id', eventId)
      .maybeSingle();

    if (existingLog && existingLog.processed) {
      return { status: 'already_processed' };
    }

    // 2. Log webhook event
    await this.supabase.from('webhook_event_logs').upsert({
      provider: provider as any,
      event_id: eventId,
      event_type: eventType,
      payload,
      processed: true,
    });

    // 3. Process payment success
    if (eventType === 'charge.success' || eventType === 'payment_intent.succeeded') {
      const providerTxId = payload?.data?.reference || payload?.data?.object?.id || payload?.providerTxId;

      if (providerTxId) {
        // Update Transaction to Succeeded
        const { data: tx } = await this.supabase
          .from('payment_transactions')
          .update({ status: 'succeeded', updated_at: new Date().toISOString() })
          .eq('provider_tx_id', providerTxId)
          .select()
          .maybeSingle();

        if (tx) {
          // Trigger Atomic Enrollment
          await this.supabase.rpc('enroll_in_program', { p_program_id: tx.program_id });
        }
      }
    }

    return { status: 'success' };
  }

  // Active Verification Endpoint for Polling
  async verifyPayment(providerTxId: string) {
    const { data: tx } = await this.supabase
      .from('payment_transactions')
      .select('*, mentorship_enrollments(id)')
      .eq('provider_tx_id', providerTxId)
      .maybeSingle();

    if (!tx) {
      throw new BadRequestException('Transaction not found');
    }

    return {
      status: tx.status,
      amount: tx.amount,
      currency: tx.currency,
      provider: tx.provider,
      enrolled: tx.status === 'succeeded',
    };
  }
}
