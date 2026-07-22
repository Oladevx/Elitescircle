import { Controller, Get } from '@nestjs/common';
import { PrayerService } from './prayer.service';

@Controller('api/v1/prayer')
export class PrayerController {
  constructor(private readonly prayerService: PrayerService) {}

  @Get('stats')
  async getStats() {
    return this.prayerService.getPrayerStats();
  }
}
