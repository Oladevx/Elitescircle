import { Controller, Get } from '@nestjs/common';
import { AnalyticsService } from './analytics.service';

@Controller('api/v1/analytics')
export class AnalyticsController {
  constructor(private readonly analyticsService: AnalyticsService) {}

  @Get('export-financial-csv')
  async exportFinancialCsv() {
    return this.analyticsService.generateFinancialCsv();
  }
}
