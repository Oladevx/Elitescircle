import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  Post,
  Query,
  UseGuards,
  Request,
  UnauthorizedException,
} from '@nestjs/common';
import { ApiTags, ApiBearerAuth } from '@nestjs/swagger';
import { CommunityService } from './community.service';
import { CreateDiscussionDto } from './dto/create-discussion.dto';
import { CreateCommentDto } from './dto/create-comment.dto';
import { SupabaseJwtGuard } from '../auth/guards/supabase-jwt.guard';
import { extractUserRole } from '../../shared/auth/get-user-role';

function resolveUser(req: any): { userId: string; userRole: string } {
  const userId: string | undefined = req.user?.sub ?? req.user?.id;
  if (!userId) {
    throw new UnauthorizedException('Missing authenticated user identity.');
  }
  return { userId, userRole: extractUserRole(req.user) };
}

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
    @Query('page') page?: string,
    @Query('limit') limit?: string,
  ) {
    const { userId, userRole } = resolveUser(req);
    return this.communityService.getMentorshipFeed(mentorshipId, userId, userRole, { page: Number(page), limit: Number(limit) });
  }

  @Post('discussions')
  async createDiscussion(
    @Request() req: any,
    @Body() dto: CreateDiscussionDto,
  ) {
    const { userId, userRole } = resolveUser(req);
    return this.communityService.createDiscussion(userId, userRole, dto);
  }

  @Get('posts/:postId/comments')
  async getComments(@Param('postId') postId: string, @Query('page') page?: string, @Query('limit') limit?: string) {
    return this.communityService.getComments(postId, { page: Number(page), limit: Number(limit) });
  }

  @Post('comments')
  async createComment(
    @Request() req: any,
    @Body() dto: CreateCommentDto,
  ) {
    const { userId, userRole } = resolveUser(req);
    return this.communityService.createComment(userId, userRole, dto);
  }

  @Delete('discussions/:id')
  async deleteDiscussion(
    @Param('id') id: string,
    @Request() req: any,
  ) {
    const { userId, userRole } = resolveUser(req);
    return this.communityService.deleteDiscussion(userId, userRole, id);
  }
}
