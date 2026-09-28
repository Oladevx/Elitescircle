import {
  Body,
  Controller,
  Get,
  Param,
  Post,
  Query,
  Request,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth } from '@nestjs/swagger';
import { BookingService } from './booking.service';
import { CreateAvailabilitySlotDto } from './dto/create-availability-slot.dto';
import { BookSlotDto } from './dto/book-slot.dto';
import { CancelBookingDto } from './dto/cancel-booking.dto';
import { SupabaseJwtGuard } from '../auth/guards/supabase-jwt.guard';

@Controller('booking')
@UseGuards(SupabaseJwtGuard)
@ApiBearerAuth()
export class BookingController {
  constructor(private readonly bookingService: BookingService) {}

  @Post('availability-slots')
  async createAvailabilitySlot(
    @Request() req: any,
    @Body() dto: CreateAvailabilitySlotDto,
  ) {
    const mentorId = req.user.sub as string;
    const mentorRole = (req.user.user_metadata?.role_primary as string) ?? 'student';
    return this.bookingService.createAvailabilitySlot(mentorId, mentorRole, dto);
  }

  @Get('mentors/:mentorId/slots')
  async getMentorAvailability(@Param('mentorId') mentorId: string, @Query('page') page?: string, @Query('limit') limit?: string) {
    return this.bookingService.getMentorAvailability(mentorId, { page: Number(page), limit: Number(limit) });
  }

  @Post('book')
  async bookSlot(@Request() req: any, @Body() dto: BookSlotDto) {
    const studentId = req.user.sub as string;
    return this.bookingService.bookSlot(studentId, dto);
  }

  @Post(':id/cancel')
  async cancelBooking(
    @Param('id') id: string,
    @Request() req: any,
    @Body() dto: CancelBookingDto,
  ) {
    const userId = req.user.sub as string;
    return this.bookingService.cancelBooking(userId, id, dto);
  }
}
