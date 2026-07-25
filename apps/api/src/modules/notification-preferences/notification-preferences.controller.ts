import {
  Body,
  Controller,
  Get,
  Put,
  Request,
} from '@nestjs/common';
import { NotificationPreferencesService } from './notification-preferences.service';
import { UpdatePreferencesDto } from './dto/update-preferences.dto';

@Controller('notifications/preferences')
export class NotificationPreferencesController {
  constructor(
    private readonly notificationPreferencesService: NotificationPreferencesService,
  ) {}

  @Get()
  async getUserPreferences(@Request() req: any) {
    const userId = req.user?.id || 'demo-user-id';
    return this.notificationPreferencesService.getUserPreferences(userId);
  }

  @Put()
  async updateUserPreferences(
    @Request() req: any,
    @Body() dto: UpdatePreferencesDto,
  ) {
    const userId = req.user?.id || 'demo-user-id';
    return this.notificationPreferencesService.updateUserPreferences(userId, dto);
  }
}
