import {
  BadRequestException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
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

@Injectable()
export class CommunityService {
  // In-memory / DB abstraction for post & comment operations
  private discussions: any[] = [];
  private comments: any[] = [];

  async getUserAccessLevel(
    mentorshipId: string,
    userId: string,
    userRole: string,
  ): Promise<UserAccessLevel> {
    const isAdmin = userRole === 'admin';
    const isMentor = userRole === 'mentor'; // In DB: check if programs.mentor_id === userId
    const isActiveStudent = true; // In DB: check enrollments.status === 'active'
    const isDepartedStudent = false; // In DB: check enrollments.status IN ('cancelled', 'refunded')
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

  async getMentorshipFeed(mentorshipId: string, userId: string, userRole: string) {
    const access = await this.getUserAccessLevel(mentorshipId, userId, userRole);
    if (!access.isAdmin && !access.isMentor && !access.isEnrolled) {
      throw new ForbiddenException(
        'Access denied: You must be enrolled in this program to view the community feed.',
      );
    }

    const posts = this.discussions.filter(
      (d) => d.mentorshipId === mentorshipId && !d.deletedAt,
    );

    return {
      mentorshipId,
      access,
      posts: posts.map((post) => ({
        ...post,
        commentCount: this.comments.filter((c) => c.postId === post.id).length,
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

    const newPost = {
      id: `post-${Date.now()}`,
      mentorshipId: dto.mentorshipId,
      authorId: userId,
      type: dto.type,
      body: dto.body,
      createdAt: new Date().toISOString(),
      deletedAt: null,
    };

    this.discussions.unshift(newPost);
    return newPost;
  }

  async getComments(postId: string) {
    return this.comments.filter((c) => c.postId === postId);
  }

  async createComment(userId: string, userRole: string, dto: CreateCommentDto) {
    const post = this.discussions.find((d) => d.id === dto.postId && !d.deletedAt);
    if (!post) {
      throw new NotFoundException('Post not found.');
    }

    const access = await this.getUserAccessLevel(post.mentorshipId, userId, userRole);
    if (!access.canWrite) {
      throw new ForbiddenException(
        'Write access disabled: Departed or un-enrolled students cannot post comments.',
      );
    }

    const newComment = {
      id: `comment-${Date.now()}`,
      postId: dto.postId,
      authorId: userId,
      body: dto.body,
      createdAt: new Date().toISOString(),
    };

    this.comments.push(newComment);
    return newComment;
  }

  async deleteDiscussion(userId: string, userRole: string, discussionId: string) {
    const post = this.discussions.find((d) => d.id === discussionId);
    if (!post) {
      throw new NotFoundException('Post not found.');
    }

    const access = await this.getUserAccessLevel(post.mentorshipId, userId, userRole);
    if (post.authorId !== userId && !access.isMentor && !access.isAdmin) {
      throw new ForbiddenException('Only the post author or mentor can delete this post.');
    }

    post.deletedAt = new Date().toISOString();
    return { success: true, message: 'Post deleted successfully.' };
  }
}
