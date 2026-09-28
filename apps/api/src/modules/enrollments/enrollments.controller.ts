import {
  Controller,
  Get,
  Post,
  Body,
  Param,
  Query,
  UseGuards,
  Req,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { EnrollmentsService } from './enrollments.service';
import { CreateEnrollmentDto } from './dto/create-enrollment.dto';
import { SupabaseJwtGuard } from '../auth/guards/supabase-jwt.guard';

@ApiTags('enrollments')
@Controller('enrollments')
export class EnrollmentsController {
  constructor(private readonly enrollmentsService: EnrollmentsService) {}

  @Post()
  @UseGuards(SupabaseJwtGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Enroll student in a program (atomic capacity row-lock)' })
  async enrollStudent(@Req() req: any, @Body() dto: CreateEnrollmentDto) {
    return this.enrollmentsService.enrollStudent(req.user.sub, dto);
  }

  @Get('my-enrollments')
  @UseGuards(SupabaseJwtGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'List all active and pending enrollments for the logged-in student' })
  async getMyEnrollments(@Req() req: any, @Query('page') page?: string, @Query('limit') limit?: string) {
    return this.enrollmentsService.getMyEnrollments(req.user.sub, { page: Number(page), limit: Number(limit) });
  }

  @Get('program/:programId/roster')
  @UseGuards(SupabaseJwtGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'List student roster for a mentor program' })
  async getProgramRoster(
    @Req() req: any,
    @Param('programId') programId: string,
    @Query('page') page?: string,
    @Query('limit') limit?: string,
  ) {
    return this.enrollmentsService.getProgramRoster(req.user.sub, programId, { page: Number(page), limit: Number(limit) });
  }
}
