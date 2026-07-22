import { Controller, Get, Query, BadRequestException } from '@nestjs/common';
import { BookingService } from './booking.service';

@Controller('api/v1/booking')
export class BookingController {
  constructor(private readonly bookingService: BookingService) {}

  @Get('slots')
  async getAvailableSlots(@Query('mentorId') mentorId: string, @Query('date') dateStr: string) {
    if (!mentorId || !dateStr) {
      throw new BadRequestException('mentorId and date (YYYY-MM-DD) query params are required');
    }
    return this.bookingService.getAvailableSlots(mentorId, dateStr);
  }
}
