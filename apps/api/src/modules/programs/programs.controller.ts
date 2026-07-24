import {
  Controller,
  Get,
  Post,
  Patch,
  Body,
  Param,
  UseGuards,
  Req,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { ProgramsService } from './programs.service';
import { CreateProgramDto, UpdateProgramDto } from './dto/create-program.dto';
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
  async getMyPrograms(@Req() req: any) {
    return this.programsService.getMentorPrograms(req.user.sub);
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
}
