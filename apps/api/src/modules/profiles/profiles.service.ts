import {
  Injectable,
  Logger,
  BadRequestException,
  ConflictException,
  NotFoundException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';
import {
  UpdateMentorProfileDto,
  SubmitVerificationDto,
  UpdateStudentProfileDto,
} from './dto/update-mentor-profile.dto';

@Injectable()
export class ProfilesService {
  private readonly logger = new Logger(ProfilesService.name);
  private supabase: SupabaseClient;

  constructor(private readonly configService: ConfigService) {
    const supabaseUrl = this.configService.get<string>('SUPABASE_URL', '');
    const serviceRoleKey = this.configService.get<string>(
      'SUPABASE_SERVICE_ROLE_KEY',
      '',
    );
    this.supabase = createClient(supabaseUrl, serviceRoleKey);
  }

  async updateMentorProfile(
    userId: string,
    dto: UpdateMentorProfileDto,
  ): Promise<{ success: boolean }> {
    if (dto.bio || dto.avatarUrl) {
      await this.supabase.from('profiles').upsert(
        {
          user_id: userId,
          bio: dto.bio,
          avatar_url: dto.avatarUrl,
        },
        { onConflict: 'user_id' },
      );
    }

    const { error } = await this.supabase.from('mentor_profiles').upsert(
      {
        user_id: userId,
        ministry_name: dto.ministryName,
        testimonies: dto.testimonies ? JSON.stringify(dto.testimonies) : null,
        social_links: dto.socialLinks || {},
      },
      { onConflict: 'user_id' },
    );

    if (error) {
      throw new BadRequestException(
        `Failed to update mentor profile: ${error.message}`,
      );
    }

    return { success: true };
  }

  async submitVerification(
    userId: string,
    dto: SubmitVerificationDto,
  ): Promise<{ success: boolean; message: string }> {
    const { data: mentor } = await this.supabase
      .from('mentor_profiles')
      .select('verification_status')
      .eq('user_id', userId)
      .single();

    if (mentor && mentor.verification_status === 'pending') {
      return {
        success: true,
        message: 'Verification submission is already under review.',
      };
    }

    const { error } = await this.supabase.from('mentor_profiles').upsert(
      {
        user_id: userId,
        testimonies: dto.referenceDetails,
        verification_status: 'pending',
        rejection_reason: null,
      },
      { onConflict: 'user_id' },
    );

    if (error) {
      throw new BadRequestException(
        `Failed to submit verification: ${error.message}`,
      );
    }

    return {
      success: true,
      message: 'Verification application submitted successfully.',
    };
  }

  async updateStudentProfile(
    userId: string,
    dto: UpdateStudentProfileDto,
  ): Promise<{ success: boolean }> {
    const { error } = await this.supabase.from('profiles').upsert(
      {
        user_id: userId,
        display_name: dto.displayName,
        avatar_url: dto.avatarUrl,
        timezone: dto.timezone,
        bio: dto.bio,
      },
      { onConflict: 'user_id' },
    );

    if (error) {
      throw new BadRequestException(
        `Failed to update student profile: ${error.message}`,
      );
    }

    return { success: true };
  }

  async getPublicMentorProfile(idOrSlug: string): Promise<any> {
    const isUuid =
      /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(
        idOrSlug,
      );

    let query = this.supabase
      .from('mentor_profiles')
      .select('*, profiles(*), programs(*)');

    if (isUuid) {
      query = query.eq('user_id', idOrSlug);
    } else {
      // PostgREST cannot filter on embedded `profiles.slug` in the same query;
      // resolve the slug via a separate profiles lookup first.
      const { data: slugProfile, error: slugError } = await this.supabase
        .from('profiles')
        .select('user_id')
        .eq('slug', idOrSlug)
        .maybeSingle();
      if (slugError || !slugProfile) {
        throw new NotFoundException('Verified mentor profile not found.');
      }
      query = query.eq('user_id', (slugProfile as { user_id: string }).user_id);
    }

    const { data, error } = await query.single();

    if (error || !data || !['verified', 'approved'].includes(String(data.verification_status).toLowerCase())) {
      throw new NotFoundException('Verified mentor profile not found.');
    }

    return data;
  }

  async deleteAccount(userId: string): Promise<{ success: boolean }> {
    // Check active programs owned by mentor
    const { data: activePrograms } = await this.supabase
      .from('programs')
      .select('id')
      .eq('mentor_id', userId)
      .eq('status', 'published');

    if (activePrograms && activePrograms.length > 0) {
      throw new ConflictException(
        'Cannot delete account while you have active published programs. Please unpublish or transfer programs first.',
      );
    }

    // Delete user
    const { error } = await this.supabase.auth.admin.deleteUser(userId);
    if (error) {
      throw new BadRequestException(`Failed to delete account: ${error.message}`);
    }

    return { success: true };
  }
}
