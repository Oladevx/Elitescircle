import {
  Body,
  Controller,
  Get,
  Param,
  Post,
  Request,
} from '@nestjs/common';
import { ReviewsService } from './reviews.service';
import { CreateReviewDto } from './dto/create-review.dto';

@Controller('reviews')
export class ReviewsController {
  constructor(private readonly reviewsService: ReviewsService) {}

  @Post()
  async createReview(
    @Request() req: any,
    @Body() dto: CreateReviewDto,
  ) {
    const studentId = req.user?.id || 'demo-user-id';
    const studentName = req.user?.name || 'Student Participant';
    return this.reviewsService.createReview(studentId, studentName, dto);
  }

  @Get('program/:programId')
  async getProgramReviews(@Param('programId') programId: string) {
    return this.reviewsService.getProgramReviews(programId);
  }

  @Get('mentor/:mentorId')
  async getMentorReputation(@Param('mentorId') mentorId: string) {
    return this.reviewsService.getMentorReputation(mentorId);
  }
}
