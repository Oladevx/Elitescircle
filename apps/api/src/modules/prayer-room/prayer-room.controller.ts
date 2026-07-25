import {
  Body,
  Controller,
  Get,
  Param,
  Post,
  Request,
} from '@nestjs/common';
import { PrayerRoomService } from './prayer-room.service';
import { CreatePrayerRequestDto } from './dto/create-prayer-request.dto';
import { CreatePrayerResponseDto } from './dto/create-prayer-response.dto';
import { DeanonymizeRequestDto } from './dto/deanonymize-request.dto';

@Controller()
export class PrayerRoomController {
  constructor(private readonly prayerRoomService: PrayerRoomService) {}

  @Get('prayer-requests')
  async getPrayerRequests() {
    return this.prayerRoomService.getPrayerRequests();
  }

  @Post('prayer-requests')
  async createPrayerRequest(
    @Request() req: any,
    @Body() dto: CreatePrayerRequestDto,
  ) {
    const userId = req.user?.id || 'demo-user-id';
    return this.prayerRoomService.createPrayerRequest(userId, dto);
  }

  @Post('prayer-requests/:id/responses')
  async createPrayerResponse(
    @Param('id') id: string,
    @Request() req: any,
    @Body() dto: CreatePrayerResponseDto,
  ) {
    const mentorId = req.user?.id || 'mentor-id';
    const mentorRole = req.user?.role || 'mentor';
    return this.prayerRoomService.createPrayerResponse(mentorId, mentorRole, {
      ...dto,
      requestId: id,
    });
  }

  @Post('admin/prayer-requests/:id/deanonymize')
  async deanonymizeRequest(
    @Param('id') id: string,
    @Request() req: any,
    @Body() dto: DeanonymizeRequestDto,
  ) {
    const adminId = req.user?.id || 'admin-id';
    const adminRole = req.user?.role || 'admin';
    return this.prayerRoomService.deanonymizeRequest(adminId, adminRole, id, dto);
  }
}
