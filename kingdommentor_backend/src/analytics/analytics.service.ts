import { Injectable, BadRequestException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';

@Injectable()
export class AnalyticsService {
  private supabase: SupabaseClient;

  constructor(private configService: ConfigService) {
    const url = this.configService.get<string>('SUPABASE_URL') || 'https://placeholder.supabase.co';
    const serviceKey = this.configService.get<string>('SUPABASE_SERVICE_ROLE_KEY') || 'placeholder-service-key';
    this.supabase = createClient(url, serviceKey);
  }

  async generateFinancialCsv() {
    const { data: txs, error } = await this.supabase
      .from('payment_transactions')
      .select('*, profiles:user_id(full_name, email)')
      .eq('status', 'succeeded')
      .order('created_at', ascending: false);

    if (error || !txs) {
      throw new BadRequestException('Failed to fetch financial audit records');
    }

    // CSV Headers
    const headers = ['Transaction ID', 'User Name', 'User Email', 'Amount Paid', 'Platform Fee (10%)', 'Net Mentor Amount (90%)', 'Currency', 'Payment Gateway', 'Date'];
    
    const rows = txs.map((tx) => [
      `'${tx.id}`,
      `'${tx.profiles?.full_name || "Buyer"}`,
      `'${tx.profiles?.email || ""}`,
      tx.amount,
      tx.platform_fee,
      tx.net_mentor_amount,
      tx.currency,
      tx.payment_gateway,
      tx.created_at,
    ]);

    const csvContent = [headers.join(','), ...rows.map((r) => r.join(','))].join('\n');
    return {
      filename: `KingdomMentor_Financial_Audit_${new Date().toISOString().split('T')[0]}.csv`,
      csvContent,
    };
  }
}
