import { Controller, Post, Body, BadRequestException } from '@nestjs/common';
import { NotificationsService } from './notifications.service';

@Controller('api/v1/notifications')
export class NotificationsController {
  constructor(private readonly notificationsService: NotificationsService) {}

  @Post('register-fcm')
  async registerFcm(@Body() body: { userId: string; deviceToken: string; platform?: string }) {
    if (!body.userId || !body.deviceToken) {
      throw new BadRequestException('userId and deviceToken are required');
    }
    return this.notificationsService.registerFcmToken(body.userId, body.deviceToken, body.platform);
  }

  @Post('dispatch')
  async dispatch(@Body() body: { userId: string; type: string; title: string; body: string; deepLink?: string }) {
    if (!body.userId || !body.title || !body.body) {
      throw new BadRequestException('userId, title, and body are required');
    }
    return this.notificationsService.dispatchNotification(body.userId, body.type, body.title, body.body, body.deepLink);
  }
}
