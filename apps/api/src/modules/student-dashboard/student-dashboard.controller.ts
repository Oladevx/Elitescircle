import { Controller, Get, UseGuards, Req } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { StudentDashboardService } from './student-dashboard.service';
import { SupabaseJwtGuard } from '../auth/guards/supabase-jwt.guard';

@ApiTags('student-dashboard')
@Controller('student/dashboard')
@UseGuards(SupabaseJwtGuard)
@ApiBearerAuth()
export class StudentDashboardController {
  constructor(private readonly dashboardService: StudentDashboardService) {}

  @Get()
  @ApiOperation({ summary: 'Get unified student dashboard home screen data' })
  async getDashboard(@Req() req: any) {
    return this.dashboardService.getStudentDashboardData(req.user.sub);
  }
}
