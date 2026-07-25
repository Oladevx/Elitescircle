import {
  Body,
  Controller,
  Get,
  Param,
  Post,
  Request,
} from '@nestjs/common';
import { BookingService } from './booking.service';
import { CreateAvailabilitySlotDto } from './dto/create-availability-slot.dto';
import { BookSlotDto } from './dto/book-slot.dto';
import { CancelBookingDto } from './dto/cancel-booking.dto';

@Controller('booking')
export class BookingController {
  constructor(private readonly bookingService: BookingService) {}

  @Post('availability-slots')
  async createAvailabilitySlot(
    @Request() req: any,
    @Body() dto: CreateAvailabilitySlotDto,
  ) {
    const mentorId = req.user?.id || 'mentor-id';
    const mentorRole = req.user?.role || 'mentor';
    return this.bookingService.createAvailabilitySlot(mentorId, mentorRole, dto);
  }

  @Get('mentors/:mentorId/slots')
  async getMentorAvailability(@Param('mentorId') mentorId: string) {
    return this.bookingService.getMentorAvailability(mentorId);
  }

  @Post('book')
  async bookSlot(@Request() req: any, @Body() dto: BookSlotDto) {
    const studentId = req.user?.id || 'demo-user-id';
    return this.bookingService.bookSlot(studentId, dto);
  }

  @Post(':id/cancel')
  async cancelBooking(
    @Param('id') id: string,
    @Request() req: any,
    @Body() dto: CancelBookingDto,
  ) {
    const userId = req.user?.id || 'demo-user-id';
    return this.bookingService.cancelBooking(userId, id, dto);
  }
}
