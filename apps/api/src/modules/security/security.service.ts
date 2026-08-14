import { Injectable } from '@nestjs/common';

@Injectable()
export class SecurityService {
  private securityEvents: any[] = [];

  async getSecurityHealth() {
    return {
      status: 'MONITORING',
      rbacGuardCoverage: null,
      globalValidationPipe: null,
      securityEventsCount: this.securityEvents.length,
      auditTimestamp: new Date().toISOString(),
    };
  }

  async getSecurityEvents() {
    return this.securityEvents;
  }

  async logSecurityEvent(
    eventType: string,
    requestPath: string,
    severity: string = 'warning',
    details: Record<string, any> = {},
    userId?: string,
  ) {
    const event = {
      id: `sec-${Date.now()}`,
      eventType,
      userId: userId || 'anonymous',
      ipAddress: '127.0.0.1',
      requestPath,
      severity,
      details,
      createdAt: new Date().toISOString(),
    };

    this.securityEvents.unshift(event);
    return event;
  }
}
