import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  Post,
  UseGuards,
  Request,
} from '@nestjs/common';
import { ApiTags, ApiBearerAuth } from '@nestjs/swagger';
import { CommunityService } from './community.service';
import { CreateDiscussionDto } from './dto/create-discussion.dto';
import { CreateCommentDto } from './dto/create-comment.dto';
import { SupabaseJwtGuard } from '../auth/guards/supabase-jwt.guard';

@ApiTags('community')
@ApiBearerAuth()
@UseGuards(SupabaseJwtGuard)
@Controller('community')
export class CommunityController {
  constructor(private readonly communityService: CommunityService) {}

  @Get('mentorship/:mentorshipId/feed')
  async getMentorshipFeed(
    @Param('mentorshipId') mentorshipId: string,
    @Request() req: any,
  ) {
    const userId = req.user!.id;
    const userRole = req.user?.role || 'student';
    return this.communityService.getMentorshipFeed(mentorshipId, userId, userRole);
  }

  @Post('discussions')
  async createDiscussion(
    @Request() req: any,
    @Body() dto: CreateDiscussionDto,
  ) {
    const userId = req.user!.id;
    const userRole = req.user?.role || 'student';
    return this.communityService.createDiscussion(userId, userRole, dto);
  }

  @Get('posts/:postId/comments')
  async getComments(@Param('postId') postId: string) {
    return this.communityService.getComments(postId);
  }

  @Post('comments')
  async createComment(
    @Request() req: any,
    @Body() dto: CreateCommentDto,
  ) {
    const userId = req.user!.id;
    const userRole = req.user?.role || 'student';
    return this.communityService.createComment(userId, userRole, dto);
  }

  @Delete('discussions/:id')
  async deleteDiscussion(
    @Param('id') id: string,
    @Request() req: any,
  ) {
    const userId = req.user!.id;
    const userRole = req.user?.role || 'student';
    return this.communityService.deleteDiscussion(userId, userRole, id);
  }
}
