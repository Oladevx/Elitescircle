import {
  Body,
  Controller,
  Get,
  Param,
  Patch,
  Post,
  Request,
} from '@nestjs/common';
import { NotificationsService } from './notifications.service';
import { RegisterFcmTokenDto } from './dto/register-fcm-token.dto';

@Controller('notifications')
export class NotificationsController {
  constructor(private readonly notificationsService: NotificationsService) {}

  @Get()
  async getUserNotifications(@Request() req: any) {
    const userId = req.user?.id || 'demo-user-id';
    return this.notificationsService.getUserNotifications(userId);
  }

  @Patch(':id/read')
  async markAsRead(@Param('id') id: string, @Request() req: any) {
    const userId = req.user?.id || 'demo-user-id';
    return this.notificationsService.markAsRead(userId, id);
  }

  @Post('read-all')
  async markAllAsRead(@Request() req: any) {
    const userId = req.user?.id || 'demo-user-id';
    return this.notificationsService.markAsRead(userId);
  }

  @Post('fcm-token')
  async registerFcmToken(
    @Request() req: any,
    @Body() dto: RegisterFcmTokenDto,
  ) {
    const userId = req.user?.id || 'demo-user-id';
    return this.notificationsService.registerFcmToken(userId, dto);
  }
}
