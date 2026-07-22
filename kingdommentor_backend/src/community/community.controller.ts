import { Controller, Post, Body, BadRequestException } from '@nestjs/common';
import { CommunityService } from './community.service';

@Controller('api/v1/community')
export class CommunityController {
  constructor(private readonly communityService: CommunityService) {}

  @Post('report')
  async reportContent(@Body() body: { reporterId: string; postId: string; reason: string }) {
    if (!body.reporterId || !body.postId || !body.reason) {
      throw new BadRequestException('reporterId, postId, and reason are required');
    }
    return this.communityService.reportContent(body.reporterId, body.postId, body.reason);
  }
}
