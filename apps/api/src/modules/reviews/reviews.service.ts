import {
  BadRequestException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';
import { CreateReviewDto } from './dto/create-review.dto';

interface ReviewRow {
  id: string;
  program_id: string;
  student_id: string;
  mentor_id: string;
  student_name: string | null;
  rating: number;
  comment: string;
  created_at: string;
  updated_at: string | null;
}

@Injectable()
export class ReviewsService {
  private supabase: SupabaseClient;

  constructor(private readonly configService: ConfigService) {
    const supabaseUrl = this.configService.get<string>('SUPABASE_URL', '');
    const serviceRoleKey = this.configService.get<string>(
      'SUPABASE_SERVICE_ROLE_KEY',
      '',
    );
    this.supabase = createClient(supabaseUrl, serviceRoleKey);
  }

  private mapReview(row: ReviewRow) {
    return {
      id: row.id,
      programId: row.program_id,
      studentId: row.student_id,
      mentorId: row.mentor_id,
      studentName: row.student_name ?? 'Student Participant',
      rating: row.rating,
      comment: row.comment,
      createdAt: row.created_at,
      updatedAt: row.updated_at,
    };
  }

  async createReview(
    studentId: string,
    studentName: string,
    dto: CreateReviewDto,
  ) {
    // Resolve the owning mentor from the programs table
    const { data: program, error: programError } = await this.supabase
      .from('programs')
      .select('id, mentor_id')
      .eq('id', dto.programId)
      .single();

    if (programError || !program) {
      throw new NotFoundException('Program not found for review.');
    }

    const mentorId: string = program.mentor_id;

    // Unique Constraint: One review per student per program (upsert on program_id + student_id)
    const { data: existing } = await this.supabase
      .from('reviews')
      .select('*')
      .eq('program_id', dto.programId)
      .eq('student_id', studentId)
      .maybeSingle();

    let review: ReviewRow;
    let reviewError: { message: string } | null = null;

    if (existing) {
      const { data, error } = await this.supabase
        .from('reviews')
        .update({
          rating: dto.rating,
          comment: dto.comment,
          student_name: studentName,
          updated_at: new Date().toISOString(),
        })
        .eq('id', existing.id)
        .select('*')
        .single();
      review = data as ReviewRow;
      reviewError = error;
    } else {
      const { data, error } = await this.supabase
        .from('reviews')
        .insert({
          program_id: dto.programId,
          student_id: studentId,
          mentor_id: mentorId,
          student_name: studentName,
          rating: dto.rating,
          comment: dto.comment,
        })
        .select('*')
        .single();
      review = data as ReviewRow;
      reviewError = error;
    }

    if (reviewError || !review) {
      throw new BadRequestException(
        `Failed to submit review: ${reviewError?.message ?? 'unknown error'}`,
      );
    }

    // Recalculate mentor aggregate rating (stored procedure from migration 00041)
    const { error: rpcError } = await this.supabase.rpc(
      'recalculate_mentor_rating_atomic',
      { p_mentor_id: mentorId },
    );

    if (rpcError) {
      throw new BadRequestException(
        `Failed to update mentor rating: ${rpcError.message}`,
      );
    }

    const { data: mentorProfile } = await this.supabase
      .from('users')
      .select('avg_rating, review_count')
      .eq('id', mentorId)
      .single();

    await this.supabase.from('audit_logs').insert({
      actor_id: studentId,
      action: 'SUBMIT_PROGRAM_REVIEW',
      target_type: 'reviews',
      target_id: review.id,
      metadata: { programId: dto.programId, rating: dto.rating },
    });

    return {
      review: this.mapReview(review),
      mentorReputation: {
        avgRating: Number(mentorProfile?.avg_rating ?? 0),
        reviewCount: mentorProfile?.review_count ?? 0,
      },
      message:
        '🌟 Review submitted successfully! Mentor public profile rating updated.',
    };
  }

  async getProgramReviews(programId: string, pagination?: { page?: number; limit?: number }) {
    const limit = Math.min(Math.max(Number(pagination?.limit) || 20, 1), 100);
    const page = Math.max(Number(pagination?.page) || 1, 1);
    const from = (page - 1) * limit;
    const { data, error } = await this.supabase
      .from('reviews')
      .select('*')
      .eq('program_id', programId)
      .order('created_at', { ascending: false })
      .range(from, from + limit - 1);

    if (error) {
      throw new BadRequestException(
        `Failed to fetch program reviews: ${error.message}`,
      );
    }

    return (data || []).map((row: ReviewRow) => this.mapReview(row));
  }

  async getMentorReputation(mentorId: string, pagination?: { page?: number; limit?: number }) {
    const limit = Math.min(Math.max(Number(pagination?.limit) || 20, 1), 100);
    const page = Math.max(Number(pagination?.page) || 1, 1);
    const from = (page - 1) * limit;
    const { data: reviews, error } = await this.supabase
      .from('reviews')
      .select('*')
      .eq('mentor_id', mentorId)
      .order('created_at', { ascending: false })
      .range(from, from + limit - 1);

    if (error) {
      throw new BadRequestException(
        `Failed to fetch mentor reviews: ${error.message}`,
      );
    }

    const { data: mentorProfile } = await this.supabase
      .from('users')
      .select('avg_rating, review_count')
      .eq('id', mentorId)
      .single();

    return {
      mentorId,
      avgRating: Number(mentorProfile?.avg_rating ?? 0),
      reviewCount: mentorProfile?.review_count ?? 0,
      reviews: (reviews || []).map((row: ReviewRow) => this.mapReview(row)),
    };
  }
}
