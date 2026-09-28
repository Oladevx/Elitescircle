import {
  ForbiddenException,
  Injectable,
  Logger,
  NotFoundException,
  ServiceUnavailableException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';
import { ContentType, CreateDiscussionDto } from './dto/create-discussion.dto';
import { CreateCommentDto } from './dto/create-comment.dto';

export interface UserAccessLevel {
  isMentor: boolean;
  isAdmin: boolean;
  isEnrolled: boolean;
  isActiveStudent: boolean;
  isDepartedStudent: boolean;
  canWrite: boolean;
}

interface DiscussionRow {
  id: string;
  mentorship_id: string;
  author_id: string;
  type: string;
  body: string;
  created_at: string;
  deleted_at: string | null;
}

@Injectable()
export class CommunityService {
  private readonly logger = new Logger(CommunityService.name);
  private supabase: SupabaseClient;

  constructor(private readonly configService: ConfigService) {
    this.supabase = createClient(
      this.configService.get<string>('SUPABASE_URL', ''),
      this.configService.get<string>('SUPABASE_SERVICE_ROLE_KEY', ''),
    );
  }

  async getUserAccessLevel(
    mentorshipId: string,
    userId: string,
    userRole: string,
  ): Promise<UserAccessLevel> {
    const isAdmin = userRole === 'admin';
    const isMentor = userRole === 'mentor';

    // Real enrollment state for this program.
    const { data: enrollment, error } = await this.supabase
      .from('enrollments')
      .select('status')
      .eq('program_id', mentorshipId)
      .eq('student_id', userId)
      .maybeSingle();

    if (error) {
      this.logger.warn(`Enrollment lookup failed: ${error.message}`);
    }

    const status = (enrollment as { status?: string } | null)?.status;
    const isActiveStudent = status === 'active';
    const isDepartedStudent =
      status === 'cancelled' || status === 'refunded' || status === 'expired';
    const isEnrolled = isActiveStudent || isDepartedStudent;

    const canWrite = isAdmin || isMentor || isActiveStudent;

    return {
      isMentor,
      isAdmin,
      isEnrolled,
      isActiveStudent,
      isDepartedStudent,
      canWrite,
    };
  }

  async getMentorshipFeed(mentorshipId: string, userId: string, userRole: string, pagination?: { page?: number; limit?: number }) {
    const access = await this.getUserAccessLevel(mentorshipId, userId, userRole);
    if (!access.isAdmin && !access.isMentor && !access.isEnrolled) {
      throw new ForbiddenException(
        'Access denied: You must be enrolled in this program to view the community feed.',
      );
    }

    const limit = Math.min(Math.max(Number(pagination?.limit) || 20, 1), 100);
    const page = Math.max(Number(pagination?.page) || 1, 1);
    const from = (page - 1) * limit;
    const { data: discussions, error } = await this.supabase
      .from('discussions')
      .select('*')
      .eq('mentorship_id', mentorshipId)
      .is('deleted_at', null)
      .order('created_at', { ascending: false })
      .range(from, from + limit - 1);

    if (error) {
      this.logger.error(`Feed query failed: ${error.message}`);
      throw new ServiceUnavailableException('Could not load the community feed.');
    }

    const postIds = (discussions || []).map((d: DiscussionRow) => d.id);

    // Comment counts grouped per post.
    const { data: comments } = await this.supabase
      .from('comments')
      .select('post_id')
      .in('post_id', postIds.length > 0 ? postIds : ['00000000-0000-0000-0000-000000000000']);

    const counts = new Map<string, number>();
    for (const c of (comments || []) as { post_id: string }[]) {
      counts.set(c.post_id, (counts.get(c.post_id) ?? 0) + 1);
    }

    return {
      mentorshipId,
      access,
      posts: (discussions || []).map((d: DiscussionRow) => ({
        id: d.id,
        mentorshipId: d.mentorship_id,
        authorId: d.author_id,
        type: d.type,
        body: d.body,
        createdAt: d.created_at,
        deletedAt: d.deleted_at,
        commentCount: counts.get(d.id) ?? 0,
      })),
    };
  }

  async createDiscussion(userId: string, userRole: string, dto: CreateDiscussionDto) {
    const access = await this.getUserAccessLevel(dto.mentorshipId, userId, userRole);

    if (!access.canWrite) {
      throw new ForbiddenException(
        'Write access disabled: Departed or un-enrolled students cannot create posts.',
      );
    }

    if (dto.type === ContentType.ANNOUNCEMENT && !access.isMentor && !access.isAdmin) {
      throw new ForbiddenException(
        'Unauthorized: Only mentors can publish announcements.',
      );
    }

    const { data, error } = await this.supabase
      .from('discussions')
      .insert({
        mentorship_id: dto.mentorshipId,
        author_id: userId,
        type: dto.type,
        body: dto.body,
      })
      .select('*')
      .single();

    if (error) {
      this.logger.error(`Discussion creation failed: ${error.message}`);
      throw new ServiceUnavailableException('Could not create the post.');
    }

    const d = data as DiscussionRow;
    return {
      id: d.id,
      mentorshipId: d.mentorship_id,
      authorId: d.author_id,
      type: d.type,
      body: d.body,
      createdAt: d.created_at,
      deletedAt: d.deleted_at,
    };
  }

  async getComments(postId: string, pagination?: { page?: number; limit?: number }) {
    const limit = Math.min(Math.max(Number(pagination?.limit) || 20, 1), 100);
    const page = Math.max(Number(pagination?.page) || 1, 1);
    const from = (page - 1) * limit;
    const { data, error } = await this.supabase
      .from('comments')
      .select('*')
      .eq('post_id', postId)
      .order('created_at', { ascending: true })
      .range(from, from + limit - 1);

    if (error) {
      this.logger.error(`Comments query failed: ${error.message}`);
      throw new ServiceUnavailableException('Could not load comments.');
    }

    return ((data || []) as any[]).map((c) => ({
      id: c.id,
      postId: c.post_id,
      authorId: c.author_id,
      body: c.body,
      createdAt: c.created_at,
    }));
  }

  async createComment(userId: string, userRole: string, dto: CreateCommentDto) {
    const { data: post, error: postErr } = await this.supabase
      .from('discussions')
      .select('*')
      .eq('id', dto.postId)
      .is('deleted_at', null)
      .maybeSingle();

    if (postErr) {
      throw new ServiceUnavailableException('Could not load the post.');
    }
    if (!post) {
      throw new NotFoundException('Post not found.');
    }
    const discussion = post as DiscussionRow;

    const access = await this.getUserAccessLevel(discussion.mentorship_id, userId, userRole);
    if (!access.canWrite) {
      throw new ForbiddenException(
        'Write access disabled: Departed or un-enrolled students cannot post comments.',
      );
    }

    const { data, error } = await this.supabase
      .from('comments')
      .insert({
        post_id: dto.postId,
        author_id: userId,
        body: dto.body,
      })
      .select('*')
      .single();

    if (error) {
      this.logger.error(`Comment creation failed: ${error.message}`);
      throw new ServiceUnavailableException('Could not create the comment.');
    }

    return {
      id: data.id,
      postId: data.post_id,
      authorId: data.author_id,
      body: data.body,
      createdAt: data.created_at,
    };
  }

  async deleteDiscussion(userId: string, userRole: string, discussionId: string) {
    const { data: post, error: postErr } = await this.supabase
      .from('discussions')
      .select('*')
      .eq('id', discussionId)
      .maybeSingle();

    if (postErr) {
      throw new ServiceUnavailableException('Could not load the post.');
    }
    if (!post) {
      throw new NotFoundException('Post not found.');
    }
    const discussion = post as DiscussionRow;

    const access = await this.getUserAccessLevel(discussion.mentorship_id, userId, userRole);
    if (discussion.author_id !== userId && !access.isMentor && !access.isAdmin) {
      throw new ForbiddenException('Only the post author or mentor can delete this post.');
    }

    const { error } = await this.supabase
      .from('discussions')
      .update({ deleted_at: new Date().toISOString() })
      .eq('id', discussionId);

    if (error) {
      throw new ServiceUnavailableException('Could not delete the post.');
    }

    return { success: true, message: 'Post deleted successfully.' };
  }
}
