import {
  Body,
  Controller,
  Get,
  Param,
  Post,
  Request,
} from '@nestjs/common';
import { EventsService } from './events.service';
import { CreateEventDto } from './dto/create-event.dto';
import { PurchaseTicketDto } from './dto/purchase-ticket.dto';
import { CheckinTicketDto } from './dto/checkin-ticket.dto';

@Controller('events')
export class EventsController {
  constructor(private readonly eventsService: EventsService) {}

  @Post()
  async createEvent(
    @Request() req: any,
    @Body() dto: CreateEventDto,
  ) {
    const organizerId = req.user?.id || 'mentor-id';
    const organizerRole = req.user?.role || 'mentor';
    return this.eventsService.createEvent(organizerId, organizerRole, dto);
  }

  @Get()
  async getEvents() {
    return this.eventsService.getEvents();
  }

  @Post('tickets/purchase')
  async purchaseTicket(
    @Request() req: any,
    @Body() dto: PurchaseTicketDto,
  ) {
    const buyerId = req.user?.id || 'demo-user-id';
    return this.eventsService.purchaseTicket(buyerId, dto);
  }

  @Post('tickets/checkin')
  async checkInTicket(
    @Request() req: any,
    @Body() dto: CheckinTicketDto,
  ) {
    const organizerId = req.user?.id || 'mentor-id';
    return this.eventsService.checkInTicket(organizerId, dto.ticketCode);
  }

  @Post(':id/cancel')
  async cancelEvent(
    @Param('id') id: string,
    @Request() req: any,
  ) {
    const organizerId = req.user?.id || 'mentor-id';
    const organizerRole = req.user?.role || 'mentor';
    return this.eventsService.cancelEvent(organizerId, organizerRole, id);
  }
}
