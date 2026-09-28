import {
  Body,
  Controller,
  Get,
  Param,
  Post,
  Query,
  Request,
  UseGuards,
} from '@nestjs/common';
import { ApiTags, ApiBearerAuth } from '@nestjs/swagger';
import { ReviewsService } from './reviews.service';
import { CreateReviewDto } from './dto/create-review.dto';
import { SupabaseJwtGuard } from '../auth/guards/supabase-jwt.guard';

@ApiTags('reviews')
@Controller('reviews')
export class ReviewsController {
  constructor(private readonly reviewsService: ReviewsService) {}

  @Post()
  @UseGuards(SupabaseJwtGuard)
  @ApiBearerAuth()
  async createReview(
    @Request() req: any,
    @Body() dto: CreateReviewDto,
  ) {
    const studentId = req.user!.id;
    const studentName = req.user?.name || 'Student Participant';
    return this.reviewsService.createReview(studentId, studentName, dto);
  }

  @Get('program/:programId')
  async getProgramReviews(@Param('programId') programId: string, @Query('page') page?: string, @Query('limit') limit?: string) {
    return this.reviewsService.getProgramReviews(programId, { page: Number(page), limit: Number(limit) });
  }

  @Get('mentor/:mentorId')
  async getMentorReputation(@Param('mentorId') mentorId: string, @Query('page') page?: string, @Query('limit') limit?: string) {
    return this.reviewsService.getMentorReputation(mentorId, { page: Number(page), limit: Number(limit) });
  }
}
