import {
  Injectable,
  Logger,
  BadRequestException,
  NotFoundException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';
import { RejectVerificationDto, SuspendUserDto } from './dto/admin-action.dto';
import { TriggerPayoutDto } from './dto/trigger-payout.dto';

@Injectable()
export class AdminService {
  private readonly logger = new Logger(AdminService.name);
  private supabase: SupabaseClient;

  constructor(private readonly configService: ConfigService) {
    const supabaseUrl = this.configService.get<string>('SUPABASE_URL', '');
    const serviceRoleKey = this.configService.get<string>(
      'SUPABASE_SERVICE_ROLE_KEY',
      '',
    );
    this.supabase = createClient(supabaseUrl, serviceRoleKey);
  }

  async getPendingVerifications(): Promise<any[]> {
    const { data, error } = await this.supabase
      .from('mentor_profiles')
      .select('*, profiles(*)')
      .eq('verification_status', 'pending');

    if (error) {
      throw new BadRequestException(
        `Failed to fetch verification queue: ${error.message}`,
      );
    }

    return data || [];
  }

  async approveVerification(
    adminId: string,
    mentorId: string,
  ): Promise<{ success: boolean }> {
    const { error } = await this.supabase
      .from('mentor_profiles')
      .update({
        verification_status: 'approved',
        verified_at: new Date().toISOString(),
        rejection_reason: null,
      })
      .eq('user_id', mentorId);

    if (error) {
      throw new BadRequestException(
        `Failed to approve verification: ${error.message}`,
      );
    }

    // Write audit log
    await this.supabase.from('audit_logs').insert({
      actor_id: adminId,
      action: 'APPROVE_MENTOR_VERIFICATION',
      target_type: 'mentor_profiles',
      target_id: mentorId,
      metadata: { status: 'approved' },
    });

    this.logger.log(`Admin ${adminId} approved mentor ${mentorId}`);
    return { success: true };
  }

  async rejectVerification(
    adminId: string,
    mentorId: string,
    dto: RejectVerificationDto,
  ): Promise<{ success: boolean }> {
    if (!dto.reason || dto.reason.trim().length === 0) {
      throw new BadRequestException('Rejection reason is required.');
    }

    const { error } = await this.supabase
      .from('mentor_profiles')
      .update({
        verification_status: 'rejected',
        rejection_reason: dto.reason,
      })
      .eq('user_id', mentorId);

    if (error) {
      throw new BadRequestException(
        `Failed to reject verification: ${error.message}`,
      );
    }

    // Write audit log
    await this.supabase.from('audit_logs').insert({
      actor_id: adminId,
      action: 'REJECT_MENTOR_VERIFICATION',
      target_type: 'mentor_profiles',
      target_id: mentorId,
      metadata: { reason: dto.reason },
    });

    this.logger.log(`Admin ${adminId} rejected mentor ${mentorId}`);
    return { success: true };
  }

  async getUsers(search?: string): Promise<any[]> {
    let query = this.supabase.from('users').select('*, profiles(*)');

    if (search && search.trim().length > 0) {
      query = query.ilike('email', `%${search.trim()}%`);
    }

    const { data, error } = await query;
    if (error) {
      throw new BadRequestException(`Failed to fetch users: ${error.message}`);
    }

    return data || [];
  }

  async suspendUser(
    adminId: string,
    userId: string,
    dto?: SuspendUserDto,
  ): Promise<{ success: boolean }> {
    const { error } = await this.supabase
      .from('users')
      .update({ is_suspended: true })
      .eq('id', userId);

    if (error) {
      throw new BadRequestException(`Failed to suspend user: ${error.message}`);
    }

    // Write audit log
    await this.supabase.from('audit_logs').insert({
      actor_id: adminId,
      action: 'SUSPEND_USER',
      target_type: 'users',
      target_id: userId,
      metadata: { note: dto?.note || 'Administrative suspension' },
    });

    this.logger.log(`Admin ${adminId} suspended user ${userId}`);
    return { success: true };
  }

  async reinstateUser(
    adminId: string,
    userId: string,
  ): Promise<{ success: boolean }> {
    const { error } = await this.supabase
      .from('users')
      .update({ is_suspended: false })
      .eq('id', userId);

    if (error) {
      throw new BadRequestException(`Failed to reinstate user: ${error.message}`);
    }

    // Write audit log
    await this.supabase.from('audit_logs').insert({
      actor_id: adminId,
      action: 'REINSTATE_USER',
      target_type: 'users',
      target_id: userId,
      metadata: { status: 'reinstated' },
    });

    this.logger.log(`Admin ${adminId} reinstated user ${userId}`);
    return { success: true };
  }

  // ── Payouts & Mentor Split Methods (Loop 15) ────────────────────────────

  async getMentorPayableBalances(): Promise<any[]> {
    const { data: mentors, error: mentorError } = await this.supabase
      .from('mentor_profiles')
      .select('user_id, ministry_name, profiles(display_name, email)');

    if (mentorError || !mentors) {
      throw new BadRequestException(`Failed to fetch mentor balances: ${mentorError?.message}`);
    }

    const balances = [];
    for (const mentor of mentors) {
      const profile = Array.isArray(mentor.profiles) ? mentor.profiles[0] : mentor.profiles;
      const { data: balanceData } = await this.supabase.rpc('get_mentor_payable_balance', {
        p_mentor_id: mentor.user_id,
      });

      balances.push({
        mentorId: mentor.user_id,
        mentorName: profile?.display_name || 'Mentor',
        email: profile?.email,
        ministryName: mentor.ministry_name,
        grossCents: balanceData?.grossCents || 0,
        feesCents: balanceData?.feesCents || 0,
        mentorEarnedCents: balanceData?.mentorEarnedCents || 0,
        payoutsPaidCents: balanceData?.payoutsPaidCents || 0,
        netBalanceCents: balanceData?.netBalanceCents || 0,
      });
    }

    return balances;
  }

  async triggerMentorPayout(
    adminId: string,
    dto: TriggerPayoutDto,
  ): Promise<{ success: boolean; data: any }> {
    if (dto.amountCents <= 0) {
      throw new BadRequestException('Payout amount must be greater than zero.');
    }

    const { data: payout, error } = await this.supabase
      .from('payouts')
      .insert({
        mentor_id: dto.mentorId,
        amount_cents: dto.amountCents,
        currency: dto.currency || 'USD',
        status: 'paid',
        payout_method: dto.payoutMethod || 'manual',
        reference_id: dto.referenceId || `po_ref_${Date.now()}`,
        processed_by: adminId,
        metadata: { notes: dto.notes || 'Admin manual payout trigger' },
      })
      .select()
      .single();

    if (error) {
      throw new BadRequestException(`Failed to trigger payout: ${error.message}`);
    }

    // Record in audit logs
    await this.supabase.from('audit_logs').insert({
      actor_id: adminId,
      action: 'TRIGGER_MENTOR_PAYOUT',
      target_type: 'payouts',
      target_id: payout.id,
      metadata: {
        mentorId: dto.mentorId,
        amountCents: dto.amountCents,
        currency: dto.currency || 'USD',
        referenceId: payout.reference_id,
      },
    });

    this.logger.log(`Admin ${adminId} triggered payout of ${dto.amountCents} cents for mentor ${dto.mentorId}`);
    return { success: true, data: payout };
  }
}
