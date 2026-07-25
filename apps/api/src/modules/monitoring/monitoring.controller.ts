import { Controller, Get } from '@nestjs/common';
import { MonitoringService } from './monitoring.service';

@Controller('health')
export class MonitoringController {
  constructor(private readonly monitoringService: MonitoringService) {}

  @Get('liveness')
  async getLivenessHealth() {
    return this.monitoringService.getLivenessHealth();
  }

  @Get('readiness')
  async getReadinessHealth() {
    return this.monitoringService.getReadinessHealth();
  }

  @Get('operational-status')
  async getOperationalStatus() {
    return this.monitoringService.getOperationalStatus();
  }
}
