import {
  Injectable,
  Logger,
  BadRequestException,
  NotFoundException,
  ConflictException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';
import { PaymentProviderFactory } from './services/payment-provider-factory.service';
import { CreatePaymentIntentDto } from './dto/create-payment-intent.dto';

@Injectable()
export class PaymentsService {
  private readonly logger = new Logger(PaymentsService.name);
  private supabase: SupabaseClient;

  constructor(
    private readonly configService: ConfigService,
    private readonly providerFactory: PaymentProviderFactory,
  ) {
    const supabaseUrl = this.configService.get<string>('SUPABASE_URL', '');
    const serviceRoleKey = this.configService.get<string>(
      'SUPABASE_SERVICE_ROLE_KEY',
      '',
    );
    this.supabase = createClient(supabaseUrl, serviceRoleKey);
  }

  async createPaymentIntent(userId: string, dto: CreatePaymentIntentDto): Promise<any> {
    // 1. Check for existing payment with identical idempotency_key
    const { data: existingPayment } = await this.supabase
      .from('payments')
      .select('*')
      .eq('idempotency_key', dto.idempotencyKey)
      .single();

    if (existingPayment) {
      this.logger.log(`Idempotency key hit for key ${dto.idempotencyKey}. Returning existing payment intent.`);
      return {
        paymentId: existingPayment.id,
        provider: existingPayment.provider,
        amountCents: existingPayment.amount_cents,
        currency: existingPayment.currency,
        status: existingPayment.status,
        providerTxId: existingPayment.provider_tx_id,
        isIdempotent: true,
      };
    }

    // 2. Fetch program and student details
    const { data: program } = await this.supabase
      .from('programs')
      .select('*, mentor_profiles(*)')
      .eq('id', dto.programId)
      .single();

    if (!program) {
      throw new NotFoundException('Program not found.');
    }

    const { data: user } = await this.supabase
      .from('users')
      .select('email')
      .eq('id', userId)
      .single();

    if (!user) {
      throw new NotFoundException('User profile not found.');
    }

    // 3. Resolve payment provider adapter using regional rules
    const defaultCountry = this.configService.get<string>('DEFAULT_PAYOUT_COUNTRY', 'NG') || 'NG';
    const defaultCurrency = this.configService.get<string>('DEFAULT_CURRENCY', 'USD') || 'USD';
    const mentorCountry = program.mentor_profiles?.payout_country || defaultCountry;
    const providerAdapter = this.providerFactory.getProvider({
      currency: program.currency,
      country: mentorCountry,
      overrideProvider: dto.providerOverride,
    });

    // 4. Create database payment record in 'pending' status
    const { data: paymentRecord, error: insertError } = await this.supabase
      .from('payments')
      .insert({
        user_id: userId,
        program_id: dto.programId,
        enrollment_id: dto.enrollmentId || null,
        amount_cents: program.price_cents,
        currency: program.currency || defaultCurrency,
        provider: providerAdapter.providerName,
        idempotency_key: dto.idempotencyKey,
        status: 'pending',
      })
      .select()
      .single();

    if (insertError) {
      throw new BadRequestException(`Failed to create payment record: ${insertError.message}`);
    }

    // 5. Initialize provider intent via adapter
    const intentResult = await providerAdapter.createIntent({
      paymentId: paymentRecord.id,
      amountCents: program.price_cents,
      currency: program.currency || defaultCurrency,
      userEmail: user.email,
      idempotencyKey: dto.idempotencyKey,
    });

    // Update payment record with provider_tx_id
    await this.supabase
      .from('payments')
      .update({ provider_tx_id: intentResult.providerTxId })
      .eq('id', paymentRecord.id);

    return {
      paymentId: paymentRecord.id,
      provider: providerAdapter.providerName,
      amountCents: program.price_cents,
      currency: program.currency || defaultCurrency,
      checkoutUrl: intentResult.checkoutUrl,
      clientSecret: intentResult.clientSecret,
      providerTxId: intentResult.providerTxId,
      status: 'pending',
    };
  }

  async handleWebhook(providerName: string, headers: any, rawBody: any): Promise<{ received: boolean; isDuplicate?: boolean }> {
    const adapter = this.providerFactory.getAdapterByName(providerName);

    const isValid = adapter.verifyWebhookSignature(headers, rawBody);
    if (!isValid) {
      this.logger.warn(`Security Warning: Invalid webhook signature received for provider ${providerName}`);
      throw new BadRequestException('Invalid signature');
    }

    const event = adapter.parseWebhookEvent(rawBody);
    this.logger.log(`Received verified webhook event [${event.eventType}] for provider ${providerName} (txId: ${event.providerTxId})`);

    // Check payment record by provider_tx_id
    const { data: payment } = await this.supabase
      .from('payments')
      .select('id, status, amount_cents, currency')
      .eq('provider_tx_id', event.providerTxId)
      .single();

    if (payment) {
      // Idempotency: no-op when the payment is already in the terminal state
      // the incoming event describes (duplicate deliveries are common).
      const terminalStates: Record<string, string[]> = {
        payment_succeeded: ['succeeded'],
        refund_created: ['refunded'],
        payment_failed: ['failed'],
      };
      if (terminalStates[event.eventType]?.includes(payment.status)) {
        this.logger.log(`Duplicate webhook event [${event.eventType}] for payment ${payment.id}. No-op returned.`);
        return { received: true, isDuplicate: true };
      }

      if (event.eventType === 'payment_succeeded') {
        // Amount reconciliation: never trust the webhook amount blindly.
        const expectedCents = payment.amount_cents;
        const receivedCents = event.amountCents;
        const currencyMatches =
          !event.currency ||
          !payment.currency ||
          String(event.currency).toUpperCase() === String(payment.currency).toUpperCase();

        if (expectedCents != null && receivedCents > 0 && (receivedCents !== expectedCents || !currencyMatches)) {
          this.logger.error(
            `Webhook amount/currency mismatch for payment ${payment.id}: expected ${expectedCents} ${payment.currency}, got ${receivedCents} ${event.currency}. Enrollment NOT finalized.`,
          );
          await this.supabase
            .from('payments')
            .update({ status: 'failed' })
            .eq('id', payment.id);
          return { received: true, isDuplicate: false };
        }

        await this.supabase.rpc('finalize_paid_enrollment_atomic', {
          p_payment_id: payment.id,
          p_provider_tx_id: event.providerTxId,
        });
      } else if (event.eventType === 'refund_created') {
        await this.supabase.rpc('revoke_refunded_enrollment_atomic', {
          p_payment_id: payment.id,
        });
      } else if (event.eventType === 'payment_failed') {
        await this.supabase
          .from('payments')
          .update({ status: 'failed' })
          .eq('id', payment.id);
      }

      return { received: true };
    }

    // Mentor subscription payments are not stored in the payments table.
    if (event.eventType === 'payment_succeeded') {
      const { data: sub } = await this.supabase
        .from('mentor_subscriptions')
        .select('id, interval')
        .eq('provider_tx_id', event.providerTxId)
        .single();

      if (sub) {
        const now = new Date();
        const periodEnd = new Date(now);
        periodEnd.setDate(now.getDate() + (sub.interval === 'annual' ? 365 : 30));

        const { error: updateError } = await this.supabase
          .from('mentor_subscriptions')
          .update({
            status: 'active',
            current_period_start: now.toISOString(),
            current_period_end: periodEnd.toISOString(),
            updated_at: now.toISOString(),
          })
          .eq('id', sub.id);

        if (updateError) {
          this.logger.error(`Failed to activate mentor subscription ${sub.id}`, updateError.message);
          throw new BadRequestException('Failed to activate mentor subscription');
        }

        this.logger.log(`Activated mentor subscription ${sub.id}`);
        return { received: true };
      }
    }

    return { received: true };
  }
}
