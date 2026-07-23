import {
  Injectable,
  Logger,
  BadRequestException,
  NotFoundException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';
import { RejectVerificationDto, SuspendUserDto } from './dto/admin-action.dto';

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
}
