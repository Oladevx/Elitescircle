import { Controller, Get } from '@nestjs/common';
import { MonitoringService } from './monitoring.service';

@Controller()
export class MonitoringController {
  constructor(private readonly monitoringService: MonitoringService) {}

  @Get('health')
  @Get('health/liveness')
  @Get('api/v1/health')
  @Get('api/v1/health/liveness')
  async getLivenessHealth() {
    return this.monitoringService.getLivenessHealth();
  }

  @Get('health/readiness')
  @Get('api/v1/health/readiness')
  async getReadinessHealth() {
    return this.monitoringService.getReadinessHealth();
  }

  @Get('health/operational-status')
  @Get('api/v1/health/operational-status')
  async getOperationalStatus() {
    return this.monitoringService.getOperationalStatus();
  }
}
