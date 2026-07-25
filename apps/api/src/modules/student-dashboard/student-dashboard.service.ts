import { Injectable, Logger, BadRequestException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';

@Injectable()
export class StudentDashboardService {
  private readonly logger = new Logger(StudentDashboardService.name);
  private supabase: SupabaseClient;

  constructor(private readonly configService: ConfigService) {
    const supabaseUrl = this.configService.get<string>('SUPABASE_URL', '');
    const serviceRoleKey = this.configService.get<string>(
      'SUPABASE_SERVICE_ROLE_KEY',
      '',
    );
    this.supabase = createClient(supabaseUrl, serviceRoleKey);
  }

  async getStudentDashboardData(studentId: string): Promise<any> {
    // 1. Fetch Student Profile (Loop 7)
    const { data: profile } = await this.supabase
      .from('profiles')
      .select('id, display_name, avatar_url, bio, timezone')
      .eq('id', studentId)
      .single();

    // 2. Fetch Active Enrollments & Programs (Loops 10-12)
    const { data: enrollments } = await this.supabase
      .from('enrollments')
      .select('id, program_id, status, created_at, programs(*)')
      .eq('student_id', studentId)
      .eq('status', 'active');

    const enrolledPrograms: any[] = [];
    let totalProgressSum = 0;

    if (enrollments && enrollments.length > 0) {
      for (const e of enrollments) {
        const program: any = e.programs;
        if (!program) continue;

        // Calculate progress percentage via get_program_completion_percentage (Loop 22)
        const { data: pctData } = await this.supabase.rpc(
          'get_program_completion_percentage',
          {
            p_student_id: studentId,
            p_program_id: program.id,
          },
        );

        const completionPct = pctData || 0;
        totalProgressSum += completionPct;

        enrolledPrograms.push({
          enrollmentId: e.id,
          programId: program.id,
          title: program.title,
          description: program.description,
          coverImageUrl: program.cover_image_url || null,
          completionPercentage: completionPct,
          enrolledAt: e.created_at,
        });
      }
    }

    const overallAverageProgress =
      enrolledPrograms.length > 0
        ? Math.round(totalProgressSum / enrolledPrograms.length)
        : 0;

    // 3. Fetch Earned Certificates (Loop 23)
    const { data: certificates } = await this.supabase
      .from('certificates')
      .select('*')
      .eq('student_id', studentId)
      .order('issued_at', { ascending: false });

    // 4. Structured Placeholders for Future Loops (Loop 29 Live Sessions & Loop 25 Community)
    const upcomingLiveSessionsPlaceholder = [
      {
        id: 'session_demo_1',
        title: 'Weekly Live Mentorship Q&A',
        mentorName: 'Dr. Emmanuel Vance',
        scheduledAt: new Date(Date.now() + 2 * 86400 * 1000).toISOString(),
        meetingUrl: 'https://zoom.us/j/elitescircle_demo',
        isPlaceholder: true,
      },
    ];

    const communityActivityPlaceholder = [
      {
        id: 'comm_demo_1',
        authorName: 'Sarah Jenkins',
        action: 'shared a reflection in Foundations Cohort',
        timeAgo: '2 hours ago',
        isPlaceholder: true,
      },
    ];

    this.logger.log(`Compiled dashboard data for student ${studentId} (${enrolledPrograms.length} programs)`);

    return {
      profile: profile || { id: studentId, display_name: 'Elites Student' },
      overallAverageProgress,
      enrolledPrograms,
      certificates: certificates || [],
      upcomingLiveSessions: upcomingLiveSessionsPlaceholder,
      communityActivity: communityActivityPlaceholder,
    };
  }
}
