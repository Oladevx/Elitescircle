import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { CreateAvailabilitySlotDto } from './dto/create-availability-slot.dto';
import { BookSlotDto } from './dto/book-slot.dto';
import { CancelBookingDto } from './dto/cancel-booking.dto';

@Injectable()
export class BookingService {
  private availabilitySlots: any[] = [];
  private bookings: any[] = [];
  private auditLogs: any[] = [];

  async createAvailabilitySlot(mentorId: string, mentorRole: string, dto: CreateAvailabilitySlotDto) {
    if (mentorRole !== 'mentor' && mentorRole !== 'admin') {
      throw new ForbiddenException('Only mentors or admins can define availability slots.');
    }

    const slot = {
      id: `slot-${Date.now()}`,
      mentorId,
      dayOfWeek: dto.dayOfWeek,
      startTime: dto.startTime,
      endTime: dto.endTime,
      timezone: dto.timezone,
      slotDurationMinutes: dto.slotDurationMinutes,
      isActive: true,
      createdAt: new Date().toISOString(),
    };

    this.availabilitySlots.push(slot);
    return slot;
  }

  async getMentorAvailability(mentorId: string) {
    const slots = this.availabilitySlots.filter((s) => s.mentorId === mentorId && s.isActive);
    const mentorBookings = this.bookings.filter(
      (b) => b.mentorId === mentorId && b.status === 'confirmed',
    );

    return {
      mentorId,
      slots,
      upcomingBookings: mentorBookings,
    };
  }

  async bookSlot(studentId: string, dto: BookSlotDto) {
    const slot = this.availabilitySlots.find((s) => s.id === dto.slotId && s.isActive);
    if (!slot) {
      throw new NotFoundException('Availability slot not found or inactive.');
    }

    // Check for concurrency / double-booking overlap
    const existing = this.bookings.find(
      (b) =>
        b.slotId === dto.slotId &&
        b.status === 'confirmed' &&
        new Date(b.startTime) < new Date(dto.endTime) &&
        new Date(b.endTime) > new Date(dto.startTime),
    );

    if (existing) {
      throw new ConflictException(
        'SLOT_DOUBLE_BOOKING_PREVENTED: This consultation slot has already been booked by another student.',
      );
    }

    const booking = {
      id: `booking-${Date.now()}`,
      slotId: dto.slotId,
      mentorId: slot.mentorId,
      studentId,
      startTime: dto.startTime,
      endTime: dto.endTime,
      status: 'confirmed',
      cancellationWindowHours: 24,
      createdAt: new Date().toISOString(),
      confirmedAt: new Date().toISOString(),
      cancelledAt: null,
      isLateCancellation: false,
    };

    this.bookings.push(booking);

    this.auditLogs.push({
      id: `audit-${Date.now()}`,
      actorId: studentId,
      action: 'BOOK_CONSULTATION_SLOT',
      targetType: 'bookings',
      targetId: booking.id,
      metadata: { slotId: dto.slotId, mentorId: slot.mentorId },
      createdAt: new Date().toISOString(),
    });

    return booking;
  }

  async cancelBooking(userId: string, bookingId: string, dto: CancelBookingDto) {
    const booking = this.bookings.find((b) => b.id === bookingId);
    if (!booking) {
      throw new NotFoundException('Booking not found.');
    }

    if (booking.studentId !== userId && booking.mentorId !== userId) {
      throw new ForbiddenException('You can only cancel your own bookings.');
    }

    const now = new Date();
    const sessionStart = new Date(booking.startTime);
    const diffHours = (sessionStart.getTime() - now.getTime()) / (1000 * 60 * 60);

    const isLateCancellation = diffHours < booking.cancellationWindowHours;

    booking.status = 'cancelled';
    booking.cancelledAt = new Date().toISOString();
    booking.isLateCancellation = isLateCancellation;

    this.auditLogs.push({
      id: `audit-${Date.now()}`,
      actorId: userId,
      action: 'CANCEL_CONSULTATION_BOOKING',
      targetType: 'bookings',
      targetId: bookingId,
      metadata: {
        hoursBeforeStart: diffHours.toFixed(1),
        isLateCancellation,
        cancellationPolicyEnforced: isLateCancellation ? 'No refund (within 24h window)' : 'Full refund eligible',
      },
      createdAt: new Date().toISOString(),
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
