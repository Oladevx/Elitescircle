import { Injectable, Logger, BadRequestException, NotFoundException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';
import { CreateCouponDto } from './dto/create-coupon.dto';

@Injectable()
export class CouponsService {
  private readonly logger = new Logger(CouponsService.name);
  private supabase: SupabaseClient;

  constructor(private readonly configService: ConfigService) {
    const supabaseUrl = this.configService.get<string>('SUPABASE_URL', '');
    const serviceRoleKey = this.configService.get<string>(
      'SUPABASE_SERVICE_ROLE_KEY',
      '',
    );
    this.supabase = createClient(supabaseUrl, serviceRoleKey);
  }

  async createCoupon(mentorId: string, dto: CreateCouponDto): Promise<any> {
    const code = dto.code.trim().toUpperCase();

    const { data, error } = await this.supabase
      .from('coupons')
      .insert({
        mentor_id: mentorId,
        program_id: dto.programId || null,
        code: code,
        discount_type: dto.discountType,
        discount_value: dto.discountValue,
        expires_at: dto.expiresAt || null,
        max_redemptions: dto.maxRedemptions || null,
      })
      .select()
      .single();

    if (error) {
      if (error.code === '23505') {
        throw new BadRequestException(`Coupon code '${code}' already exists for your catalog.`);
      }
      throw new BadRequestException(`Failed to create coupon: ${error.message}`);
    }

    this.logger.log(`Mentor ${mentorId} created coupon ${code}`);
    return data;
  }

  async getMentorCoupons(mentorId: string): Promise<any[]> {
    const { data, error } = await this.supabase
      .from('coupons')
      .select('*, programs(title)')
      .eq('mentor_id', mentorId)
      .order('created_at', { ascending: false });

    if (error) {
      throw new BadRequestException(`Failed to fetch coupons: ${error.message}`);
    }

    return data || [];
  }

  async applyCouponAtomic(
    code: string,
    mentorId: string,
    programId: string,
    originalPriceCents: number,
  ): Promise<any> {
    const { data, error } = await this.supabase.rpc('apply_coupon_atomic', {
      p_code: code,
      p_mentor_id: mentorId,
      p_program_id: programId,
      p_original_price_cents: originalPriceCents,
    });

    if (error) {
      this.logger.warn(`Coupon application failed for code ${code}: ${error.message}`);
      throw new BadRequestException(error.message);
    }

    return data;
  }
}
