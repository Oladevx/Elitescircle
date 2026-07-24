import {
  Controller,
  Post,
  Get,
  Patch,
  Delete,
  Body,
  Param,
  UseGuards,
  Req,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { CurriculumService } from './curriculum.service';
import { CreateModuleDto, UpdateModuleDto } from './dto/create-module.dto';
import { CreateLessonDto, UpdateLessonDto } from './dto/create-lesson.dto';
import { ReorderModulesDto, ReorderLessonsDto } from './dto/reorder-curriculum.dto';
import { SupabaseJwtGuard } from '../auth/guards/supabase-jwt.guard';

@ApiTags('curriculum')
@Controller('curriculum')
@UseGuards(SupabaseJwtGuard)
@ApiBearerAuth()
export class CurriculumController {
  constructor(private readonly curriculumService: CurriculumService) {}

  // ── Module Endpoints ─────────────────────────────────────────────────────

  @Post('modules')
  @ApiOperation({ summary: 'Create a new module within a program' })
  async createModule(@Req() req: any, @Body() dto: CreateModuleDto) {
    return this.curriculumService.createModule(req.user.sub, dto);
  }

  @Get('programs/:programId/modules')
  @ApiOperation({ summary: 'Get ordered modules and lessons for a program' })
  async getProgramModules(@Param('programId') programId: string) {
    return this.curriculumService.getProgramModules(programId);
  }

  @Patch('modules/:id')
  @ApiOperation({ summary: 'Update module title/description' })
  async updateModule(@Param('id') id: string, @Body() dto: UpdateModuleDto) {
    return this.curriculumService.updateModule(id, dto);
  }

  @Post('modules/reorder')
  @ApiOperation({ summary: 'Reorder modules contiguously' })
  async reorderModules(@Body() dto: ReorderModulesDto) {
    return this.curriculumService.reorderModules(dto);
  }

  @Delete('modules/:id')
  @ApiOperation({ summary: 'Delete module (or soft-archive if student progress exists)' })
  async deleteModule(@Param('id') id: string) {
    return this.curriculumService.deleteModuleSafe(id);
  }

  // ── Lesson Endpoints ─────────────────────────────────────────────────────

  @Post('lessons')
  @ApiOperation({ summary: 'Create a lesson with optional drip_available_at scheduling' })
  async createLesson(@Body() dto: CreateLessonDto) {
    return this.curriculumService.createLesson(dto);
  }

  @Patch('lessons/:id')
  @ApiOperation({ summary: 'Update lesson details, content type, or drip date' })
  async updateLesson(@Param('id') id: string, @Body() dto: UpdateLessonDto) {
    return this.curriculumService.updateLesson(id, dto);
  }

  @Post('lessons/reorder')
  @ApiOperation({ summary: 'Reorder lessons contiguously within a module' })
  async reorderLessons(@Body() dto: ReorderLessonsDto) {
    return this.curriculumService.reorderLessons(dto);
  }

  @Delete('lessons/:id')
  @ApiOperation({ summary: 'Delete lesson (or soft-archive if progress exists)' })
  async deleteLesson(@Param('id') id: string) {
    return this.curriculumService.deleteLesson(id);
  }
}
