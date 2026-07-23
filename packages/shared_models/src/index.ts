// ============================================================
// KingdomMentor — Shared TypeScript Models
// These types are the source of truth.
// Dart equivalents are generated/maintained in apps/app/lib/data/models/
// ============================================================

// ── Enums ────────────────────────────────────────────────────

export type UserRole = 'student' | 'mentor' | 'admin';

export type VerificationStatus = 'pending' | 'approved' | 'rejected';

export type ProgramType = 'cohort' | 'self_paced' | 'one_on_one';

export type ProgramStatus = 'draft' | 'published' | 'archived';

export type PaymentProvider = 'paystack' | 'flutterwave' | 'stripe';

export type PaymentStatus = 'pending' | 'succeeded' | 'failed' | 'refunded';

export type EnrollmentStatus = 'active' | 'completed' | 'refunded' | 'cancelled';

export type LessonType = 'video' | 'audio' | 'pdf' | 'slides' | 'text';

export type BookingStatus = 'pending' | 'confirmed' | 'cancelled' | 'completed';

export type PrayerStatus = 'open' | 'answered' | 'closed';

export type NotificationChannel = 'fcm' | 'email' | 'sms' | 'in_app';

export type ContentType = 'discussion' | 'prayer' | 'testimony' | 'announcement';

export type ProductType = 'ebook' | 'course_download' | 'audio' | 'template';

export type EventType = 'in_person' | 'online' | 'hybrid';

export type SubmissionType = 'text' | 'file' | 'link';

export type OrgType = 'church' | 'ministry' | 'business' | 'individual';

export type PayoutStatus = 'pending' | 'processing' | 'paid' | 'failed';

// ── Core Models ───────────────────────────────────────────────

export interface User {
  id: string;
  email: string;
  role_primary: UserRole;
  created_at: string;
}

export interface Profile {
  user_id: string;
  display_name: string;
  bio: string | null;
  avatar_url: string | null;
  timezone: string | null;
}

export interface MentorProfile {
  user_id: string;
  ministry_name: string | null;
  testimonies: string | null;
  social_links: Record<string, string> | null;
  verification_status: VerificationStatus;
  verified_at: string | null;
}

export interface Program {
  id: string;
  mentor_id: string;
  title: string;
  description: string;
  type: ProgramType;
  price_cents: number;
  currency: string;
  max_students: number | null;
  duration_days: number | null;
  status: ProgramStatus;
  published_at: string | null;
  deleted_at: string | null;
}

export interface Enrollment {
  id: string;
  program_id: string;
  student_id: string;
  status: EnrollmentStatus;
  enrolled_at: string;
  payment_id: string | null;
}

export interface Payment {
  id: string;
  user_id: string;
  provider: PaymentProvider;
  provider_ref: string;
  amount_cents: number;
  currency: string;
  platform_fee_cents: number;
  status: PaymentStatus;
  idempotency_key: string;
}

// ── API Response Wrappers ─────────────────────────────────────

export interface ApiResponse<T> {
  data: T;
  message?: string;
}

export interface ApiListResponse<T> {
  data: T[];
  count: number;
  page: number;
  pageSize: number;
}

export interface ApiError {
  statusCode: number;
  message: string;
  error: string;
  timestamp: string;
  path: string;
}
