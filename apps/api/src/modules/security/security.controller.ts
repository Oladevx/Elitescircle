import {
  Controller,
  Get,
} from '@nestjs/common';
import { SecurityService } from './security.service';

@Controller('security')
export class SecurityController {
  constructor(private readonly securityService: SecurityService) {}

  @Get('health')
  async getSecurityHealth() {
    return this.securityService.getSecurityHealth();
  }

  @Get('events')
  async getSecurityEvents() {
    return this.securityService.getSecurityEvents();
  }
}
