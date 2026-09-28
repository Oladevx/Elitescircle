import {
  Body,
  Controller,
  Get,
  Param,
  Post,
  Query,
  Request,
  UnauthorizedException,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { SupabaseJwtGuard } from '../auth/guards/supabase-jwt.guard';
import { CallsService } from './calls.service';
import { CreateCallDto } from './dto/create-call.dto';

function resolveUserId(req: any): string {
  const userId: string | undefined = req.user?.sub ?? req.user?.id;
  if (!userId) {
    throw new UnauthorizedException('Missing authenticated user identity.');
  }
  return userId;
}

@ApiTags('calls')
@ApiBearerAuth()
@UseGuards(SupabaseJwtGuard)
@Controller('calls')
export class CallsController {
  constructor(private readonly callsService: CallsService) {}

  @Post()
  async startCall(@Request() req: any, @Body() dto: CreateCallDto) {
    return this.callsService.startCall(resolveUserId(req), dto);
  }

  @Post(':id/accept')
  async acceptCall(@Param('id') id: string, @Request() req: any) {
    return this.callsService.acceptCall(resolveUserId(req), id);
  }

  @Post(':id/decline')
  async declineCall(@Param('id') id: string, @Request() req: any) {
    return this.callsService.declineCall(resolveUserId(req), id);
  }

  @Post(':id/end')
  async endCall(@Param('id') id: string, @Request() req: any) {
    return this.callsService.endCall(resolveUserId(req), id);
  }

  @Get(':id/token')
  async getCallToken(@Param('id') id: string, @Request() req: any) {
    const userId = resolveUserId(req);
    const displayName = req.user?.email?.split('@')[0] ?? userId;
    return this.callsService.getCallToken(userId, id, displayName);
  }

  @Get()
  async getCallHistory(@Request() req: any, @Query('limit') limit?: string) {
    const parsed = Number.parseInt(limit ?? '', 10);
    return this.callsService.getCallHistory(
      resolveUserId(req),
      Number.isFinite(parsed) && parsed > 0 ? Math.min(parsed, 100) : 50,
    );
  }
}
