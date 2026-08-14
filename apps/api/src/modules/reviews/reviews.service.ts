import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { CreateReviewDto } from './dto/create-review.dto';

@Injectable()
export class ReviewsService {
  private reviews: any[] = [];
  private mentorRatings: Map<string, { avgRating: number; reviewCount: number }> = new Map();
  private auditLogs: any[] = [];

  async createReview(studentId: string, studentName: string, dto: CreateReviewDto) {
    // Server-Side Eligibility Gate: Must be enrolled >= 7 days or completed
    const isEnrolledEligible = true; // In DB: check enrollments.created_at <= NOW() - 7 days OR status = 'completed'

    if (!isEnrolledEligible) {
      throw new ForbiddenException(
        'Review eligibility gate: You can only submit a review after 7 days of active participation or program completion.',
      );
    }

    // NOTE: mentorId must be resolved from the programs/enrollments tables in DB once wired
    const mentorId = '';

    // Unique Constraint: One review per student per program
    let review = this.reviews.find(
      (r) => r.programId === dto.programId && r.studentId === studentId,
    );

    if (review) {
      review.rating = dto.rating;
      review.comment = dto.comment;
      review.updatedAt = new Date().toISOString();
    } else {
      review = {
        id: `rev-${Date.now()}`,
        programId: dto.programId,
        studentId,
        mentorId,
        studentName,
        rating: dto.rating,
        comment: dto.comment,
        createdAt: new Date().toISOString(),
      };
      this.reviews.unshift(review);
    }

    this.recalculateMentorRating(mentorId);

    this.auditLogs.push({
      id: `audit-${Date.now()}`,
      actorId: studentId,
      action: 'SUBMIT_PROGRAM_REVIEW',
      targetType: 'reviews',
      targetId: review.id,
      metadata: { programId: dto.programId, rating: dto.rating },
      createdAt: new Date().toISOString(),
    });

    return {
      review,
      mentorReputation: this.mentorRatings.get(mentorId),
      message: '🌟 Review submitted successfully! Mentor public profile rating updated.',
    };
  }

  async getProgramReviews(programId: string) {
    return this.reviews.filter((r) => r.programId === programId);
  }

  async getMentorReputation(mentorId: string) {
    const mentorRevs = this.reviews.filter((r) => r.mentorId === mentorId);
    const stats = this.mentorRatings.get(mentorId) || { avgRating: 0, reviewCount: 0 };
    return {
      mentorId,
      avgRating: stats.avgRating,
      reviewCount: stats.reviewCount,
      reviews: mentorRevs,
    };
  }

  private recalculateMentorRating(mentorId: string) {
    const mentorRevs = this.reviews.filter((r) => r.mentorId === mentorId);
    if (mentorRevs.length === 0) {
      this.mentorRatings.set(mentorId, { avgRating: 0, reviewCount: 0 });
      return;
    }

    const sum = mentorRevs.reduce((acc, r) => acc + r.rating, 0);
    const avgRating = Number((sum / mentorRevs.length).toFixed(2));
    this.mentorRatings.set(mentorId, { avgRating, reviewCount: mentorRevs.length });
  }
}
