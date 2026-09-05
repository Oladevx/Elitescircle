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
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { SupabaseJwtGuard } from '../auth/guards/supabase-jwt.guard';
import { CallsService } from './calls.service';
import { CreateCallDto } from './dto/create-call.dto';

@ApiTags('calls')
@ApiBearerAuth()
@UseGuards(SupabaseJwtGuard)
@Controller('calls')
export class CallsController {
  constructor(private readonly callsService: CallsService) {}

  @Post()
  async startCall(@Request() req: any, @Body() dto: CreateCallDto) {
    return this.callsService.startCall(req.user!.id, dto);
  }

  @Post(':id/accept')
  async acceptCall(@Param('id') id: string, @Request() req: any) {
    return this.callsService.acceptCall(req.user!.id, id);
  }

  @Post(':id/decline')
  async declineCall(@Param('id') id: string, @Request() req: any) {
    return this.callsService.declineCall(req.user!.id, id);
  }

  @Post(':id/end')
  async endCall(@Param('id') id: string, @Request() req: any) {
    return this.callsService.endCall(req.user!.id, id);
  }

  @Get(':id/token')
  async getCallToken(@Param('id') id: string, @Request() req: any) {
    const displayName = req.user?.email?.split('@')[0] ?? req.user!.id;
    return this.callsService.getCallToken(req.user!.id, id, displayName);
  }

  @Get()
  async getCallHistory(@Request() req: any, @Query('limit') limit?: string) {
    const parsed = Number.parseInt(limit ?? '', 10);
    return this.callsService.getCallHistory(
      req.user!.id,
      Number.isFinite(parsed) && parsed > 0 ? Math.min(parsed, 100) : 50,
    );
  }
}
