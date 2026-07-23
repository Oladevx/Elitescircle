-- ============================================================
-- KingdomMentor Migration 00014: Production Indexing Strategy
-- High-priority indexes to optimize core query patterns from day one.
-- ============================================================

-- Prevent duplicate active enrollments
CREATE UNIQUE INDEX enrollments_program_student_idx ON enrollments(program_id, student_id);

-- Prevent double-processing payment webhooks via idempotency key
CREATE UNIQUE INDEX payments_idempotency_key_idx ON payments(idempotency_key);

-- Prevent duplicate lesson progress entries
CREATE UNIQUE INDEX progress_student_lesson_idx ON progress(student_id, lesson_id);

-- Feed & realtime community queries
CREATE INDEX discussions_mentorship_created_idx ON discussions(mentorship_id, created_at DESC);

-- Booking availability lookups
CREATE INDEX availability_mentor_start_idx ON availability_slots(mentor_id, start_time);

-- Public certificate verification lookups
CREATE UNIQUE INDEX certificates_verify_code_idx ON certificates(verify_code);

-- Performance & lookup optimization
CREATE INDEX enrollments_student_id_idx ON enrollments(student_id);
CREATE INDEX payments_user_id_idx ON payments(user_id);
CREATE INDEX notifications_user_id_read_idx ON notifications(user_id, read_at);
CREATE INDEX lessons_module_order_idx ON lessons(module_id, order_index);
CREATE INDEX events_starts_at_idx ON events(starts_at);
