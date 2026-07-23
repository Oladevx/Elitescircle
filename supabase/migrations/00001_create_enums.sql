-- ============================================================
-- KingdomMentor Migration 00001: Postgres Enums
-- Defines type safety across status/type columns throughout the schema.
-- ============================================================

CREATE TYPE user_role AS ENUM ('student', 'mentor', 'admin');

CREATE TYPE verification_status AS ENUM ('pending', 'approved', 'rejected');

CREATE TYPE program_type AS ENUM ('cohort', 'self_paced', 'one_on_one');

CREATE TYPE program_status AS ENUM ('draft', 'published', 'archived');

CREATE TYPE payment_provider AS ENUM ('paystack', 'flutterwave', 'stripe');

CREATE TYPE payment_status AS ENUM ('pending', 'succeeded', 'failed', 'refunded');

CREATE TYPE enrollment_status AS ENUM ('active', 'completed', 'refunded', 'cancelled');

CREATE TYPE lesson_type AS ENUM ('video', 'audio', 'pdf', 'slides', 'text');

CREATE TYPE booking_status AS ENUM ('pending', 'confirmed', 'cancelled', 'completed');

CREATE TYPE prayer_status AS ENUM ('open', 'answered', 'closed');

CREATE TYPE notification_channel AS ENUM ('fcm', 'email', 'sms', 'in_app');

CREATE TYPE content_type AS ENUM ('discussion', 'prayer', 'testimony', 'announcement');

CREATE TYPE product_type AS ENUM ('ebook', 'course_download', 'audio', 'template');

CREATE TYPE event_type AS ENUM ('in_person', 'online', 'hybrid');

CREATE TYPE submission_type AS ENUM ('text', 'file', 'link');

CREATE TYPE org_type AS ENUM ('church', 'ministry', 'business', 'individual');

CREATE TYPE payout_status AS ENUM ('pending', 'processing', 'paid', 'failed');
