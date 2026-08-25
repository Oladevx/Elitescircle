import {
  Body,
  Controller,
  Get,
  Put,
  Request,
  UseGuards,
} from '@nestjs/common';
import { ApiTags, ApiBearerAuth } from '@nestjs/swagger';
import { NotificationPreferencesService } from './notification-preferences.service';
import { UpdatePreferencesDto } from './dto/update-preferences.dto';
import { SupabaseJwtGuard } from '../auth/guards/supabase-jwt.guard';

@ApiTags('notification-preferences')
@ApiBearerAuth()
@UseGuards(SupabaseJwtGuard)
@Controller('notifications/preferences')
export class NotificationPreferencesController {
  constructor(
    private readonly notificationPreferencesService: NotificationPreferencesService,
  ) {}

  @Get()
  async getUserPreferences(@Request() req: any) {
    const userId = req.user!.id;
    return this.notificationPreferencesService.getUserPreferences(userId);
  }

  @Put()
  async updateUserPreferences(
    @Request() req: any,
    @Body() dto: UpdatePreferencesDto,
  ) {
    const userId = req.user!.id;
    return this.notificationPreferencesService.updateUserPreferences(userId, dto);
  }
}
