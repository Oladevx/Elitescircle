import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';
import { PaymentProviderFactory } from './payment-provider-factory.service';

@Injectable()
export class PaymentReconciliationService {
  private readonly logger = new Logger(PaymentReconciliationService.name);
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

  /**
   * Self-Healing Reconciliation Engine (Loop 14)
   * Scans for pending payments older than 5 minutes, polls provider APIs, and self-heals mismatches.
   */
  async reconcilePendingPayments(): Promise<{ scannedCount: number; healedCount: number }> {
    this.logger.log('Starting payment reconciliation scan for pending transactions...');

    const fiveMinutesAgo = new Date(Date.now() - 5 * 60 * 1000).toISOString();

    const { data: pendingPayments, error } = await this.supabase
      .from('payments')
      .select('*')
      .eq('status', 'pending')
      .lt('created_at', fiveMinutesAgo);

    if (error || !pendingPayments) {
      this.logger.error(`Reconciliation query failed: ${error?.message}`);
      return { scannedCount: 0, healedCount: 0 };
    }

    let healedCount = 0;

    for (const payment of pendingPayments) {
      try {
        let adapter: any;
        try {
          adapter = this.providerFactory.getAdapterByName(payment.provider);
        } catch (err: any) {
          // No provider client available — do NOT auto-finalize. Leave pending.
          this.logger.warn(`Reconciliation: unknown provider for payment ${payment.id}; leaving pending.`);
          continue;
        }
        if (!adapter || typeof adapter.verifyPaymentStatus !== 'function') {
          // No provider verification API wired up — never mark succeeded on
          // local fields alone (e.g. provider_tx_id presence). Leave pending.
          this.logger.warn(`Reconciliation: no provider verification for payment ${payment.id}; leaving pending.`);
          continue;
        }

        // Only mark succeeded if provider verification says so.
        const isProviderSuccess = await adapter.verifyPaymentStatus(payment.provider_tx_id);
        if (isProviderSuccess) {
          const { data: result, error: rpcError } = await this.supabase.rpc(
            'finalize_paid_enrollment_atomic',
            {
              p_payment_id: payment.id,
              p_provider_tx_id: payment.provider_tx_id,
            },
          );

          if (!rpcError && result?.status === 'succeeded') {
            healedCount += 1;
            this.logger.log(`Self-healed pending payment ${payment.id} for user ${payment.user_id}`);
          }
        }
      } catch (err: any) {
        this.logger.error(`Reconciliation failed for payment ${payment.id}: ${err.message}`);
      }
    }

    this.logger.log(`Payment reconciliation scan complete. Scanned: ${pendingPayments.length}, Healed: ${healedCount}`);
    return { scannedCount: pendingPayments.length, healedCount };
  }
}
