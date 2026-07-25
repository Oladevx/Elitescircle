import { Controller, Get } from '@nestjs/common';
import { PerformanceService } from './performance.service';

@Controller('performance')
export class PerformanceController {
  constructor(private readonly performanceService: PerformanceService) {}

  @Get('benchmarks')
  async getPerformanceBenchmarks() {
    return this.performanceService.getPerformanceBenchmarks();
  }

  @Get('mentor-directory')
  async getCachedMentorDirectory() {
    return this.performanceService.getCachedMentorDirectory();
  }
}
