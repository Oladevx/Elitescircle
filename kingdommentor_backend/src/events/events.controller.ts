import { Controller, Get, Param } from '@nestjs/common';
import { EventsService } from './events.service';

@Controller('api/v1/events')
export class EventsController {
  constructor(private readonly eventsService: EventsService) {}

  @Get('ticket-qr/:code')
  async validateTicketQr(@Param('code') code: string) {
    return this.eventsService.validateTicketQr(code);
  }
}
