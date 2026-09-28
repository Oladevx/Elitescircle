import {
  Body,
  Controller,
  Get,
  Param,
  Post,
  Query,
  Request,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth } from '@nestjs/swagger';
import { PrayerRoomService } from './prayer-room.service';
import { CreatePrayerRequestDto } from './dto/create-prayer-request.dto';
import { CreatePrayerResponseDto } from './dto/create-prayer-response.dto';
import { DeanonymizeRequestDto } from './dto/deanonymize-request.dto';
import { SupabaseJwtGuard } from '../auth/guards/supabase-jwt.guard';
import { RolesGuard } from '../admin/guards/roles.guard';
import { Roles } from '../admin/decorators/roles.decorator';

@Controller()
@UseGuards(SupabaseJwtGuard)
@ApiBearerAuth()
export class PrayerRoomController {
  constructor(private readonly prayerRoomService: PrayerRoomService) {}

  @Get('prayer-requests')
  async getPrayerRequests(@Query('page') page?: string, @Query('limit') limit?: string) {
    return this.prayerRoomService.getPrayerRequests({ page: Number(page), limit: Number(limit) });
  }

  @Post('prayer-requests')
  async createPrayerRequest(
    @Request() req: any,
    @Body() dto: CreatePrayerRequestDto,
  ) {
    const userId = req.user.sub as string;
    return this.prayerRoomService.createPrayerRequest(userId, dto);
  }

  @Post('prayer-requests/:id/responses')
  async createPrayerResponse(
    @Param('id') id: string,
    @Request() req: any,
    @Body() dto: CreatePrayerResponseDto,
  ) {
    const mentorId = req.user.sub as string;
    const mentorRole = (req.user.user_metadata?.role_primary as string) ?? 'student';
    return this.prayerRoomService.createPrayerResponse(mentorId, mentorRole, {
      ...dto,
      requestId: id,
    });
  }

  @Post('admin/prayer-requests/:id/deanonymize')
  @UseGuards(SupabaseJwtGuard, RolesGuard)
  @Roles('admin')
  async deanonymizeRequest(
    @Param('id') id: string,
    @Request() req: any,
    @Body() dto: DeanonymizeRequestDto,
  ) {
    const adminId = req.user.sub as string;
    const adminRole = (req.user.user_metadata?.role_primary as string) ?? 'student';
    return this.prayerRoomService.deanonymizeRequest(adminId, adminRole, id, dto);
  }
}
