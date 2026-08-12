import { Controller, Get } from '@nestjs/common';
import { ApiTags, ApiOperation } from '@nestjs/swagger';

@ApiTags('health')
@Controller('health')
export class HealthController {
  @Get()
  @ApiOperation({ summary: 'Health check endpoint' })
  check(): { status: string; timestamp: string; service: string } {
    return {
      status: 'ok',
      timestamp: new Date().toISOString(),
      service: 'elitescircle-api',
    };
  }

  @Get('liveness')
  @ApiOperation({ summary: 'Liveness probe (Render health check path)' })
  liveness(): { status: string; timestamp: string; service: string } {
    return this.check();
  }
}
