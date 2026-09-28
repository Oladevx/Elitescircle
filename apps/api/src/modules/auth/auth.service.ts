import { Injectable, Logger, BadRequestException, ForbiddenException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';
import { SyncUserDto, RoleUpgradeRequestDto } from './dto/sync-user.dto';

@Injectable()
export class AuthService {
  private readonly logger = new Logger(AuthService.name);
  private supabase: SupabaseClient;

  constructor(private readonly configService: ConfigService) {
    const supabaseUrl = this.configService.get<string>('SUPABASE_URL', '');
    const serviceRoleKey = this.configService.get<string>(
      'SUPABASE_SERVICE_ROLE_KEY',
      '',
    );

    this.supabase = createClient(supabaseUrl, serviceRoleKey);
  }

  async syncUser(dto: SyncUserDto): Promise<{ success: boolean }> {
    const { userId, email, displayName, role } = dto;
    // Fail closed: clients may only self-assign student|mentor. Reject `admin`.
    if ((role as string) === 'admin') {
      throw new ForbiddenException('Self-assigning the admin role is not allowed.');
    }
    const userRole = role === 'mentor' ? 'mentor' : 'student';
    const name = displayName || email.split('@')[0];

    // Upsert into users table
    const { error: userError } = await this.supabase.from('users').upsert(
      {
        id: userId,
        email: email,
        role_primary: userRole,
      },
      { onConflict: 'id' },
    );

    if (userError) {
      this.logger.error(`Failed to sync user ${userId}: ${userError.message}`);
      throw new BadRequestException(`User sync failed: ${userError.message}`);
    }

    // Upsert into profiles table
    const { error: profileError } = await this.supabase.from('profiles').upsert(
      {
        user_id: userId,
        display_name: name,
      },
      { onConflict: 'user_id' },
    );

    if (profileError) {
      this.logger.error(
        `Failed to sync profile for ${userId}: ${profileError.message}`,
      );
    }

    // If role is mentor, create mentor_profiles row
    if (userRole === 'mentor') {
      await this.supabase.from('mentor_profiles').upsert(
        {
          user_id: userId,
          verification_status: 'pending',
        },
        { onConflict: 'user_id' },
      );
    }

    this.logger.log(`User synced successfully: ${userId} (${userRole})`);
    return { success: true };
  }

  async requestMentorUpgrade(
    userId: string,
    dto: RoleUpgradeRequestDto,
  ): Promise<{ success: boolean; message: string }> {
    const { error } = await this.supabase.from('mentor_profiles').upsert(
      {
        user_id: userId,
        testimonies: dto.reason,
        ministry_name: dto.ministryName || null,
        verification_status: 'pending',
      },
      { onConflict: 'user_id' },
    );

    if (error) {
      throw new BadRequestException(
        `Failed to submit mentor application: ${error.message}`,
      );
    }

    return {
      success: true,
      message: 'Mentor application submitted and pending admin review.',
    };
  }

  async getCurrentUser(userId: string): Promise<any> {
    const { data: user, error } = await this.supabase
      .from('users')
      .select('*, profiles(*), mentor_profiles(*)')
      .eq('id', userId)
      .single();

    if (error) {
      throw new BadRequestException(`User not found: ${error.message}`);
    }

    return user;
  }
}
