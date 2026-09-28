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
import { EventsService } from './events.service';
import { CreateEventDto } from './dto/create-event.dto';
import { PurchaseTicketDto } from './dto/purchase-ticket.dto';
import { CheckinTicketDto } from './dto/checkin-ticket.dto';
import { SupabaseJwtGuard } from '../auth/guards/supabase-jwt.guard';

@Controller('events')
@UseGuards(SupabaseJwtGuard)
@ApiBearerAuth()
export class EventsController {
  constructor(private readonly eventsService: EventsService) {}

  @Post()
  async createEvent(
    @Request() req: any,
    @Body() dto: CreateEventDto,
  ) {
    const organizerId = req.user.sub as string;
    const organizerRole = (req.user.user_metadata?.role_primary as string) ?? 'student';
    return this.eventsService.createEvent(organizerId, organizerRole, dto);
  }

  @Get()
  async getEvents(@Query('page') page?: string, @Query('limit') limit?: string) {
    return this.eventsService.getEvents({ page: Number(page), limit: Number(limit) });
  }

  @Post('tickets/purchase')
  async purchaseTicket(
    @Request() req: any,
    @Body() dto: PurchaseTicketDto,
  ) {
    const buyerId = req.user.sub as string;
    return this.eventsService.purchaseTicket(buyerId, dto);
  }

  @Post('tickets/checkin')
  async checkInTicket(
    @Request() req: any,
    @Body() dto: CheckinTicketDto,
  ) {
    const organizerId = req.user.sub as string;
    return this.eventsService.checkInTicket(organizerId, dto.ticketCode);
  }

  @Post(':id/cancel')
  async cancelEvent(
    @Param('id') id: string,
    @Request() req: any,
  ) {
    const organizerId = req.user.sub as string;
    const organizerRole = (req.user.user_metadata?.role_primary as string) ?? 'student';
    return this.eventsService.cancelEvent(organizerId, organizerRole, id);
  }
}
