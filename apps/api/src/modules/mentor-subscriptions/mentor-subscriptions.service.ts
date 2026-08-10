import {
  Injectable,
  Logger,
  BadRequestException,
  NotFoundException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';
import { PaymentProviderFactory } from '../payments/services/payment-provider-factory.service';
import { CreateSubscriptionCheckoutDto } from './dto/create-subscription-checkout.dto';

@Injectable()
export class MentorSubscriptionsService {
  private readonly logger = new Logger(MentorSubscriptionsService.name);
  private supabase: SupabaseClient;

  constructor(
    private readonly configService: ConfigService,
    private readonly providerFactory: PaymentProviderFactory,
  ) {
    const url = this.configService.get<string>('SUPABASE_URL', '');
    const key = this.configService.get<string>('SUPABASE_SERVICE_ROLE_KEY', '');
    this.supabase = createClient(url, key);
  }

  private getPlanAmount(tier: string, interval: string): number {
    const multiplier = interval === 'annual' ? 10 : 1;
    if (tier === 'premium') return 900 * multiplier;
    if (tier === 'pro') return 1900 * multiplier;
    return 0;
  }

  private getIntervalDays(interval: string): number {
    return interval === 'annual' ? 365 : 30;
  }

  async createCheckout(mentorId: string, dto: CreateSubscriptionCheckoutDto) {
    if ((dto.tier as string) === 'starter') {
      throw new BadRequestException('Starter tier is free; no checkout required.');
    }

    const amountCents = this.getPlanAmount(dto.tier, dto.interval);

    const { data: user, error: userError } = await this.supabase
      .from('users')
      .select('email')
      .eq('id', mentorId)
      .single();

    if (userError || !user?.email) {
      throw new NotFoundException('Mentor user not found.');
    }

    const currency = 'NGN';
    const provider = this.providerFactory.getProvider({
      currency,
      country: 'NG',
      overrideProvider: dto.providerOverride,
    });

    const now = new Date();
    const periodEnd = new Date(now);
    periodEnd.setDate(now.getDate() + this.getIntervalDays(dto.interval));

    const { data: sub, error: insertError } = await this.supabase
      .from('mentor_subscriptions')
      .insert({
        mentor_id: mentorId,
        tier: dto.tier,
        interval: dto.interval,
        status: 'pending',
        amount_cents: amountCents,
        currency,
        current_period_start: now.toISOString(),
        current_period_end: periodEnd.toISOString(),
        metadata: { idempotency_key: dto.idempotencyKey },
      })
      .select()
      .single();

    if (insertError) {
      throw new BadRequestException(`Failed to create subscription record: ${insertError.message}`);
    }

    const intent = await provider.createIntent({
      paymentId: sub.id,
      amountCents,
      currency,
      userEmail: user.email,
      idempotencyKey: dto.idempotencyKey,
      metadata: {
        type: 'mentor_subscription',
        mentor_id: mentorId,
        subscription_id: sub.id,
        tier: dto.tier,
        interval: dto.interval,
      },
    });

    await this.supabase
      .from('mentor_subscriptions')
      .update({ provider_tx_id: intent.providerTxId })
      .eq('id', sub.id);

    return {
      subscriptionId: sub.id,
      provider: provider.providerName,
      amountCents,
      currency,
      checkoutUrl: intent.checkoutUrl,
      status: 'pending',
    };
  }

  async getActiveSubscription(mentorId: string) {
    const { data } = await this.supabase
      .from('mentor_subscriptions')
      .select('*')
      .eq('mentor_id', mentorId)
      .in('status', ['active', 'trialing'])
      .gte('current_period_end', new Date().toISOString())
      .order('current_period_end', { ascending: false })
      .limit(1)
      .single();
    return data || null;
  }

  async canCreateProgram(mentorId: string) {
    const active = await this.getActiveSubscription(mentorId);
    const tier = active?.tier || 'starter';

    const { count, error } = await this.supabase
      .from('programs')
      .select('*', { count: 'exact', head: true })
      .eq('mentor_id', mentorId)
      .neq('status', 'draft');

    if (error) {
      this.logger.error('Failed to count mentor programs', error.message);
    }

    const limits: Record<string, number> = { starter: 1, premium: 10, pro: 9999 };
    const current = count ?? 0;
    return {
      allowed: current < limits[tier],
      tier,
      current,
      limit: limits[tier],
    };
  }

  async activateByProviderTxId(providerTxId: string) {
    const { data: sub } = await this.supabase
      .from('mentor_subscriptions')
      .select('*')
      .eq('provider_tx_id', providerTxId)
      .single();

    if (!sub) return false;

    const now = new Date();
    const periodEnd = new Date(now);
    periodEnd.setDate(now.getDate() + this.getIntervalDays(sub.interval));

    const { error } = await this.supabase
      .from('mentor_subscriptions')
      .update({
        status: 'active',
        current_period_start: now.toISOString(),
        current_period_end: periodEnd.toISOString(),
        updated_at: now.toISOString(),
      })
      .eq('id', sub.id);

    if (error) {
      this.logger.error('Failed to activate mentor subscription', error.message);
      return false;
    }

    this.logger.log(`Activated mentor subscription ${sub.id} for mentor ${sub.mentor_id}`);
    return true;
  }
}
