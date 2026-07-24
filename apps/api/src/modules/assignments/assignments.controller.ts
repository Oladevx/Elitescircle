import {
  Controller,
  Post,
  Get,
  Body,
  Param,
  UseGuards,
  Req,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { AssignmentsService } from './assignments.service';
import { CreateAssignmentDto } from './dto/create-assignment.dto';
import { SubmitAssignmentDto } from './dto/submit-assignment.dto';
import { GradeSubmissionDto } from './dto/grade-submission.dto';
import { SupabaseJwtGuard } from '../auth/guards/supabase-jwt.guard';

@ApiTags('assignments')
@Controller('assignments')
@UseGuards(SupabaseJwtGuard)
@ApiBearerAuth()
export class AssignmentsController {
  constructor(private readonly assignmentsService: AssignmentsService) {}

  @Post()
  @ApiOperation({ summary: 'Create assignment prompt tied to a lesson' })
  async createAssignment(@Body() dto: CreateAssignmentDto) {
    return this.assignmentsService.createAssignment(dto);
  }

  @Get('lesson/:lessonId')
  @ApiOperation({ summary: 'Get assignments for a lesson' })
  async getLessonAssignments(@Param('lessonId') lessonId: string) {
    return this.assignmentsService.getLessonAssignments(lessonId);
  }

  @Post('submit')
  @ApiOperation({ summary: 'Submit versioned assignment response (text or file upload)' })
  async submitAssignment(@Req() req: any, @Body() dto: SubmitAssignmentDto) {
    return this.assignmentsService.submitAssignment(req.user.sub, dto);
  }

  @Get(':id/my-submissions')
  @ApiOperation({ summary: 'Get version submission history for logged-in student' })
  async getMySubmissions(@Req() req: any, @Param('id') assignmentId: string) {
    return this.assignmentsService.getStudentSubmissions(req.user.sub, assignmentId);
  }

  @Get(':id/roster')
  @ApiOperation({ summary: 'Get student submission roster for mentor grading' })
  async getAssignmentRoster(@Param('id') assignmentId: string) {
    return this.assignmentsService.getAssignmentSubmissionsRoster(assignmentId);
  }

  @Post('submissions/grade')
  @ApiOperation({ summary: 'Grade a student submission and issue feedback' })
  async gradeSubmission(@Req() req: any, @Body() dto: GradeSubmissionDto) {
    return this.assignmentsService.gradeSubmission(req.user.sub, dto);
  }
}
