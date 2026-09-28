import {
  Controller,
  Get,
  Post,
  Patch,
  Body,
  Param,
  Query,
  UseGuards,
  Req,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { ProgramsService } from './programs.service';
import { CreateProgramDto, UpdateProgramDto } from './dto/create-program.dto';
import { CreateCohortScheduleDto, UpdateCohortScheduleDto } from './dto/create-cohort-schedule.dto';
import { SupabaseJwtGuard } from '../auth/guards/supabase-jwt.guard';

@ApiTags('programs')
@Controller('programs')
export class ProgramsController {
  constructor(private readonly programsService: ProgramsService) {}

  @Post()
  @UseGuards(SupabaseJwtGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Create a new draft mentorship program' })
  async createProgram(@Req() req: any, @Body() dto: CreateProgramDto) {
    return this.programsService.createProgram(req.user.sub, dto);
  }

  @Get('my-programs')
  @UseGuards(SupabaseJwtGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'List all programs created by the logged-in mentor' })
  async getMyPrograms(@Req() req: any, @Query('page') page?: string, @Query('limit') limit?: string) {
    return this.programsService.getMentorPrograms(req.user.sub, { page: Number(page), limit: Number(limit) });
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get program details by ID' })
  async getProgramById(@Param('id') id: string) {
    return this.programsService.getProgramById(id);
  }

  @Patch(':id')
  @UseGuards(SupabaseJwtGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Update program details' })
  async updateProgram(
    @Req() req: any,
    @Param('id') id: string,
    @Body() dto: UpdateProgramDto,
  ) {
    return this.programsService.updateProgram(req.user.sub, id, dto);
  }

  @Post(':id/publish')
  @UseGuards(SupabaseJwtGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Publish program (requires verification if price > 0)' })
  async publishProgram(@Req() req: any, @Param('id') id: string) {
    return this.programsService.publishProgram(req.user.sub, id);
  }

  @Post(':id/close')
  @UseGuards(SupabaseJwtGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Close program to new enrollments' })
  async closeProgram(@Req() req: any, @Param('id') id: string) {
    return this.programsService.closeProgram(req.user.sub, id);
  }

  @Post(':id/archive')
  @UseGuards(SupabaseJwtGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Archive program (blocked if active enrollments exist)' })
  async archiveProgram(@Req() req: any, @Param('id') id: string) {
    return this.programsService.archiveProgram(req.user.sub, id);
  }

  // ── Cohort Schedule Endpoints (Loop 11) ──────────────────────────────────

  @Post(':id/cohorts')
  @UseGuards(SupabaseJwtGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Create a cohort schedule for a program' })
  async createCohortSchedule(
    @Req() req: any,
    @Param('id') programId: string,
    @Body() dto: CreateCohortScheduleDto,
  ) {
    return this.programsService.createCohortSchedule(req.user.sub, programId, dto);
  }

  @Patch(':id/cohorts/:cohortId')
  @UseGuards(SupabaseJwtGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Update a cohort schedule (emits domain event if active students exist)' })
  async updateCohortSchedule(
    @Req() req: any,
    @Param('cohortId') cohortId: string,
    @Body() dto: UpdateCohortScheduleDto,
  ) {
    return this.programsService.updateCohortSchedule(req.user.sub, cohortId, dto);
  }

  @Get(':id/cohorts')
  @ApiOperation({ summary: 'Get cohort schedules for a program' })
  async getCohortSchedules(@Param('id') programId: string) {
    return this.programsService.getCohortSchedules(programId);
  }
}
