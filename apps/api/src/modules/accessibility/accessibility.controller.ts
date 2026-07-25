import { Controller, Get } from '@nestjs/common';
import { AccessibilityService } from './accessibility.service';

@Controller('accessibility')
export class AccessibilityController {
  constructor(
    private readonly accessibilityService: AccessibilityService,
  ) {}

  @Get('health')
  async getAccessibilityHealth() {
    return this.accessibilityService.getAccessibilityHealth();
  }

  @Get('walkthrough')
  async getWalkthroughResults() {
    return this.accessibilityService.getWalkthroughResults();
  }
}
