import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';
import { CreateAvailabilitySlotDto } from './dto/create-availability-slot.dto';
import { BookSlotDto } from './dto/book-slot.dto';
import { CancelBookingDto } from './dto/cancel-booking.dto';

interface AvailabilitySlotRow {
  id: string;
  mentor_id: string;
  day_of_week: number;
  start_time: string;
  end_time: string;
  timezone: string;
  slot_duration_minutes: number;
  is_active: boolean;
  created_at: string;
}

interface BookingRow {
  id: string;
  slot_id: string;
  mentor_id: string;
  student_id: string;
  start_time: string;
  end_time: string;
  status: string;
  cancellation_window_hours: number;
  created_at: string;
  confirmed_at: string | null;
  cancelled_at: string | null;
  is_late_cancellation: boolean | null;
}

@Injectable()
export class BookingService {
  private supabase: SupabaseClient;

  constructor(private readonly configService: ConfigService) {
    const supabaseUrl = this.configService.get<string>('SUPABASE_URL', '');
    const serviceRoleKey = this.configService.get<string>(
      'SUPABASE_SERVICE_ROLE_KEY',
      '',
    );
    this.supabase = createClient(supabaseUrl, serviceRoleKey);
  }

  private mapSlot(row: AvailabilitySlotRow) {
    return {
      id: row.id,
      mentorId: row.mentor_id,
      dayOfWeek: row.day_of_week,
      startTime: row.start_time,
      endTime: row.end_time,
      timezone: row.timezone,
      slotDurationMinutes: row.slot_duration_minutes,
      isActive: row.is_active,
      createdAt: row.created_at,
    };
  }

  private mapBooking(row: BookingRow) {
    return {
      id: row.id,
      slotId: row.slot_id,
      mentorId: row.mentor_id,
      studentId: row.student_id,
      startTime: row.start_time,
      endTime: row.end_time,
      status: row.status,
      cancellationWindowHours: row.cancellation_window_hours,
      createdAt: row.created_at,
      confirmedAt: row.confirmed_at,
      cancelledAt: row.cancelled_at,
      isLateCancellation: row.is_late_cancellation ?? false,
    };
  }

  async createAvailabilitySlot(
    mentorId: string,
    mentorRole: string,
    dto: CreateAvailabilitySlotDto,
  ) {
    if (mentorRole !== 'mentor' && mentorRole !== 'admin') {
      throw new ForbiddenException(
        'Only mentors or admins can define availability slots.',
      );
    }

    const { data, error } = await this.supabase
      .from('availability_slots')
      .insert({
        mentor_id: mentorId,
        day_of_week: dto.dayOfWeek,
        start_time: dto.startTime,
        end_time: dto.endTime,
        timezone: dto.timezone,
        slot_duration_minutes: dto.slotDurationMinutes,
        is_active: true,
      })
      .select('*')
      .single();

    if (error) {
      throw new BadRequestException(
        `Failed to create availability slot: ${error.message}`,
      );
    }

    return this.mapSlot(data as AvailabilitySlotRow);
  }

  async getMentorAvailability(mentorId: string, pagination?: { page?: number; limit?: number }) {
    const limit = Math.min(Math.max(Number(pagination?.limit) || 20, 1), 100);
    const page = Math.max(Number(pagination?.page) || 1, 1);
    const from = (page - 1) * limit;
    const { data: slots, error: slotsError } = await this.supabase
      .from('availability_slots')
      .select('*')
      .eq('mentor_id', mentorId)
      .eq('is_active', true)
      .order('created_at', { ascending: true })
      .range(from, from + limit - 1);

    if (slotsError) {
      throw new BadRequestException(
        `Failed to fetch availability slots: ${slotsError.message}`,
      );
    }

    const { data: bookings, error: bookingsError } = await this.supabase
      .from('bookings')
      .select('*')
      .eq('mentor_id', mentorId)
      .eq('status', 'confirmed')
      .order('start_time', { ascending: true });

    if (bookingsError) {
      throw new BadRequestException(
        `Failed to fetch mentor bookings: ${bookingsError.message}`,
      );
    }

    return {
      mentorId,
      slots: (slots || []).map((row: AvailabilitySlotRow) => this.mapSlot(row)),
      upcomingBookings: (bookings || []).map((row: BookingRow) =>
        this.mapBooking(row),
      ),
    };
  }

  async bookSlot(studentId: string, dto: BookSlotDto) {
    // Server-side time validation (fail fast, do not trust client).
    const start = new Date(dto.startTime);
    const end = new Date(dto.endTime);
    if (Number.isNaN(start.getTime()) || Number.isNaN(end.getTime())) {
      throw new BadRequestException('Invalid booking start/end time.');
    }
    if (!(start < end)) {
      throw new BadRequestException('Booking start time must be before end time.');
    }
    if (start <= new Date()) {
      throw new BadRequestException('Booking start time must be in the future.');
    }

    const { data: slot, error: slotError } = await this.supabase
      .from('availability_slots')
      .select('*')
      .eq('id', dto.slotId)
      .eq('is_active', true)
      .single();

    if (slotError || !slot) {
      throw new NotFoundException('Availability slot not found or inactive.');
    }

    // Duration must match the slot's configured duration when known.
    if (slot.slot_duration_minutes) {
      const durationMin = (end.getTime() - start.getTime()) / (1000 * 60);
      if (Math.abs(durationMin - slot.slot_duration_minutes) > 0.5) {
        throw new BadRequestException('Booking duration does not match the slot duration.');
      }
    }

    // Check for concurrency / double-booking overlap
    const { data: existing } = await this.supabase
      .from('bookings')
      .select('id')
      .eq('slot_id', dto.slotId)
      .eq('status', 'confirmed')
      .lt('start_time', dto.endTime)
      .gt('end_time', dto.startTime)
      .limit(1);

    if (existing && existing.length > 0) {
      throw new ConflictException(
        'SLOT_DOUBLE_BOOKING_PREVENTED: This consultation slot has already been booked by another student.',
      );
    }

    const { data: booking, error: insertError } = await this.supabase
      .from('bookings')
      .insert({
        slot_id: dto.slotId,
        mentor_id: slot.mentor_id,
        student_id: studentId,
        start_time: dto.startTime,
        end_time: dto.endTime,
        status: 'confirmed',
        cancellation_window_hours: 24,
        confirmed_at: new Date().toISOString(),
      })
      .select('*')
      .single();

    if (insertError) {
      // Best-effort atomic guard: a unique-constraint race means another
      // request booked the slot concurrently — surface as a conflict.
      const msg = (insertError.message || '').toLowerCase();
      if (msg.includes('duplicate') || msg.includes('unique') || (insertError as any).code === '23505') {
        // Re-check overlap to confirm the race before reporting conflict.
        const { data: raced } = await this.supabase
          .from('bookings')
          .select('id')
          .eq('slot_id', dto.slotId)
          .eq('status', 'confirmed')
          .lt('start_time', dto.endTime)
          .gt('end_time', dto.startTime)
          .limit(1);
        if (raced && raced.length > 0) {
          throw new ConflictException(
            'SLOT_DOUBLE_BOOKING_PREVENTED: This consultation slot has already been booked by another student.',
          );
        }
        throw new ConflictException('Booking conflict: slot was just taken. Please choose another time.');
      }
      throw new BadRequestException(`Booking failed: ${insertError.message}`);
    }

    await this.supabase.from('audit_logs').insert({
      actor_id: studentId,
      action: 'BOOK_CONSULTATION_SLOT',
      target_type: 'bookings',
      target_id: booking.id,
      metadata: { slotId: dto.slotId, mentorId: slot.mentor_id },
    });

    return this.mapBooking(booking as BookingRow);
  }

  async cancelBooking(userId: string, bookingId: string, dto: CancelBookingDto) {
    const { data: booking, error: fetchError } = await this.supabase
      .from('bookings')
      .select('*')
      .eq('id', bookingId)
      .single();

    if (fetchError || !booking) {
      throw new NotFoundException('Booking not found.');
    }

    if (booking.student_id !== userId && booking.mentor_id !== userId) {
      throw new ForbiddenException('You can only cancel your own bookings.');
    }

    const now = new Date();
    const sessionStart = new Date(booking.start_time);
    const diffHours =
      (sessionStart.getTime() - now.getTime()) / (1000 * 60 * 60);

    const isLateCancellation =
      diffHours < (booking.cancellation_window_hours ?? 24);

    const { error: updateError } = await this.supabase
      .from('bookings')
      .update({
        status: 'cancelled',
        cancelled_at: now.toISOString(),
        is_late_cancellation: isLateCancellation,
      })
      .eq('id', bookingId);

    if (updateError) {
      throw new BadRequestException(
        `Failed to cancel booking: ${updateError.message}`,
      );
    }

    await this.supabase.from('audit_logs').insert({
      actor_id: userId,
      action: 'CANCEL_CONSULTATION_BOOKING',
      target_type: 'bookings',
      target_id: bookingId,
      metadata: {
        hoursBeforeStart: diffHours.toFixed(1),
        isLateCancellation,
        cancellationPolicyEnforced: isLateCancellation
          ? 'No refund (within 24h window)'
          : 'Full refund eligible',
        reason: dto.reason ?? null,
      },
    });

    return {
      bookingId,
      status: 'cancelled',
      isLateCancellation,
      policyNotice: isLateCancellation
        ? 'Cancelled inside 24h window: non-refundable late cancellation.'
        : 'Cancelled >=24h before session: full refund / free reschedule eligible.',
    };
  }
}
