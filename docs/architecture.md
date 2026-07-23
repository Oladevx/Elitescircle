# KingdomMentor — Engineering Blueprint

> **This document is the canonical reference for the entire KingdomMentor build.**
> Every Antigravity prompt must read this before starting any loop.
> Do not introduce new architectural patterns without flagging the deviation and reasoning first.

**Last Updated:** 2026-07-23
**Status:** APPROVED & LOCKED

---

## Confirmed Stack Decisions

| Layer | Technology | Notes |
|---|---|---|
| Mobile/Web App | Flutter 3.44+ + Riverpod 2.x | Single codebase: Android, iOS, Web |
| Marketing Site | Next.js 14+ (App Router) | SEO shell only |
| Backend API | NestJS 10+ | Modular monolith |
| Database | Supabase / Postgres | Free tier: dev + prod projects |
| File Storage | Cloudflare R2 | Signed URLs, direct client uploads |
| Payments (default) | **Paystack** | Africa-first; Flutterwave secondary; Stripe for USD/diaspora |
| Live Video | Jitsi Meet | Public server for MVP |
| Push Notifications | Firebase Cloud Messaging (FCM) | |
| Auth | Supabase Auth | JWT via JWKS |
| State (Flutter) | Riverpod 2.x | AsyncNotifier pattern |
| Router (Flutter) | go_router 13+ | |
| NestJS Host | Render (free tier) | Cold starts acceptable at MVP scale |
| Flutter Web Host | Firebase Hosting | |
| Next.js Host | Vercel | |
| Brand Positioning | Broadly Christian discipleship | Not narrowly Apostolic/Prophetic |

---

## Part 1 — System Design

### 1.1 Architecture Style: Modular Monolith

**Decision: Modular Monolith on NestJS, with Supabase handling CRUD + realtime + auth directly from the client where safe.**

Reasoning:
- At 100–10,000 users, microservices add operational overhead with zero benefit.
- Modular monolith = one NestJS deployable, internally organized into strict feature modules with enforced module boundaries (no module reaches into another's repository layer directly — only through its public service interface).
- Clean extraction path later: if `payments` or `ai` ever need to scale independently, they're already isolated — extract without a rewrite.
- Supabase handles what it's good at directly from Flutter (auth, simple CRUD behind RLS, realtime subscriptions). NestJS only sits in front of things that need server-side trust: payment webhook verification, AI calls, certificate generation, admin actions requiring audit logging.

### 1.2 Service Boundaries (within the monolith)

```
apps/
  api/                    ← NestJS modular monolith
    src/
      modules/
        auth/             ← Supabase auth webhook sync, role management
        profiles/         ← Mentor/Student profile CRUD, verification workflow
        mentorship/       ← Programs, cohorts, enrollment, capacity logic
        payments/         ← Paystack/Flutterwave/Stripe adapters, webhooks, platform fee, payouts
        community/        ← Discussions, prayer requests (scoped), testimonies, moderation
        learning/         ← Modules, lessons, assignments, quizzes, progress
        certificates/     ← Completion detection, PDF generation
        booking/          ← Availability, slot holds, consultation booking
        live-sessions/    ← Jitsi room provisioning, access tokens, recording metadata
        prayer-room/      ← Platform-wide prayer requests, anonymity handling
        store/            ← Digital products, entitlements, downloads
        events/           ← Events, ticketing, check-in
        notifications/    ← Trigger registry, channel routing (FCM/email/SMS/in-app)
        analytics/        ← Metric computation, rollups
        admin/            ← User mgmt, verification queue, audit log, abuse queue
        ai/               ← Disciple Assistant (RAG), Study Companion, Prayer Assistant, Sermon Search
      shared/
        guards/           ← RBAC guard, ownership guard
        interceptors/     ← Audit logging, response shaping
        dto/              ← Shared request/response contracts
  web/                    ← Next.js — public marketing site, mentor public profiles, SEO, blog
  app/                    ← Flutter — the actual product (web + Android + iOS)
    lib/
      core/               ← Theming, routing, error handling, env config
      data/               ← Supabase client, repositories (one per module above)
      state/              ← Riverpod providers, one group per module
      features/           ← One folder per module above, containing screens + widgets
      shared/             ← Reusable widgets, responsive layout helpers
packages/
  shared_models/          ← Dart AND TypeScript models kept in sync
```

### 1.3 Modular Monolith vs Microservices

| Factor | Modular Monolith (chosen) | Microservices |
|---|---|---|
| Solo-dev velocity | High — one deploy, one debugger | Low — coordination overhead |
| Infra cost at MVP scale | One small server/container | Multiple services + networking = $$$ |
| Path to scale later | Extract hot modules when needed | Already there, but paid from day 1 |
| Failure isolation | Lower — bug in one module can affect process | Higher — isolated failure domains |
| **Verdict** | **Right choice until real scale pain** | Premature for this stage |

### 1.4 Core Workflows

**Auth Flow:**
```
Flutter app → Supabase Auth (email/social) → JWT issued
→ NestJS validates JWT on every protected call via Supabase JWKS
→ role claim checked by RBAC guard
```

**Authorization Flow:**
```
Request → JWT decoded → role + resource ownership checked
→ RLS enforces at DB layer as second line of defense
(never trust app-layer checks alone)
```

**Payment Flow:**
```
Student initiates payment → NestJS creates Paystack/Flutterwave/Stripe payment intent
→ Flutter opens provider checkout
→ Provider webhook hits NestJS → signature verified → idempotency key checked
→ enrollment/entitlement granted in DB transaction
→ confirmation notification queued
```

**Notification Flow:**
```
Any module emits a domain event (e.g. EnrollmentCreated)
→ Notifications module event listener picks it up
→ checks user's channel preferences
→ routes to FCM/email/SMS/in-app
→ logs delivery status
```

**File Upload Flow:**
```
Flutter requests signed upload URL from NestJS
→ uploads directly to Cloudflare R2 (bypasses API server)
→ NestJS notified of completion → metadata row created
→ signed read URLs generated on demand
```

**AI Workflow (Disciple Assistant):**
```
Mentor uploads teaching → content chunked + embedded
→ vector stored, scoped by mentor_id
→ Student asks question → retrieval scoped to that mentor's vectors
→ Claude/Gemini call with retrieved context
→ response includes source citation + disclaimer
```

**Cohort Workflow:**
```
Mentor creates program (draft) → publishes
→ students enroll (capacity check via DB transaction, not app-layer)
→ cohort reaches max → auto-closes
→ mentor runs sessions/content
→ completion triggers certificate
```

**Messaging Workflow:**
```
Community discussions use Supabase realtime channels scoped per mentorship_id
→ Flutter subscribes directly (no NestJS in hot path for reads)
→ writes go through RLS-protected Supabase inserts
→ NestJS only for moderation actions needing audit logging
```

---

## Part 2 — Database Schema

### 2.1 Core Tables

```
users                  (id uuid PK, email text unique, role_primary user_role, created_at timestamptz)
profiles               (user_id FK→users, display_name text, bio text, avatar_url text, timezone text)
mentor_profiles        (user_id FK→users, ministry_name text, testimonies text, social_links jsonb,
                         verification_status verification_status enum, verified_at timestamptz)
organizations          (id uuid PK, name text, type org_type enum, owner_id FK→users)
programs               (id uuid PK, mentor_id FK→mentor_profiles, title text, description text,
                         type program_type enum, price_cents int, currency text, max_students int,
                         duration_days int, status program_status enum, published_at timestamptz,
                         deleted_at timestamptz)
cohort_schedule        (id uuid PK, program_id FK→programs, weekly_slots jsonb, timezone text)
enrollments            (id uuid PK, program_id FK→programs, student_id FK→users,
                         status enrollment_status enum, enrolled_at timestamptz,
                         payment_id FK→payments nullable)
payments               (id uuid PK, user_id FK→users, provider payment_provider enum,
                         provider_ref text, amount_cents int, currency text,
                         platform_fee_cents int, status payment_status enum,
                         idempotency_key uuid unique)
payouts                (id uuid PK, mentor_id FK→mentor_profiles, amount_cents int,
                         status payout_status enum, paid_at timestamptz)
discussions            (id uuid PK, mentorship_id FK→programs, author_id FK→users,
                         type content_type enum, body text, created_at timestamptz,
                         deleted_at timestamptz)
comments               (id uuid PK, post_id FK→discussions, author_id FK→users,
                         body text, created_at timestamptz)
modules                (id uuid PK, program_id FK→programs, title text, order_index int)
lessons                (id uuid PK, module_id FK→modules, type lesson_type enum,
                         content_url text, order_index int, drip_available_at timestamptz)
assignments            (id uuid PK, lesson_id FK→lessons, prompt text,
                         submission_type submission_type enum)
submissions            (id uuid PK, assignment_id FK→assignments, student_id FK→users,
                         content text, grade numeric, feedback text)
quizzes                (id uuid PK, lesson_id FK→lessons, questions jsonb)
quiz_attempts          (id uuid PK, quiz_id FK→quizzes, student_id FK→users,
                         score numeric, passed bool)
progress               (id uuid PK, student_id FK→users, lesson_id FK→lessons,
                         status text, completed_at timestamptz)
certificates           (id uuid PK, enrollment_id FK→enrollments, issued_at timestamptz,
                         pdf_url text, verify_code text unique)
availability_slots     (id uuid PK, mentor_id FK→mentor_profiles, start_time timestamptz,
                         end_time timestamptz, timezone text)
bookings               (id uuid PK, slot_id FK→availability_slots, student_id FK→users,
                         status booking_status enum, fee_payment_id FK→payments nullable)
live_sessions          (id uuid PK, program_id FK→programs nullable,
                         booking_id FK→bookings nullable, jitsi_room_id text unique,
                         scheduled_at timestamptz, recording_url text)
prayer_requests        (id uuid PK, author_id FK→users nullable, body text,
                         is_anonymous bool, status prayer_status enum)
prayer_responses       (id uuid PK, prayer_request_id FK→prayer_requests,
                         mentor_id FK→users, body text)
products               (id uuid PK, mentor_id FK→mentor_profiles, type product_type enum,
                         title text, price_cents int, file_url text, deleted_at timestamptz)
orders                 (id uuid PK, product_id FK→products, buyer_id FK→users,
                         payment_id FK→payments)
events                 (id uuid PK, organizer_id FK→users, title text, type event_type enum,
                         starts_at timestamptz, location text, capacity int)
ticket_tiers           (id uuid PK, event_id FK→events, name text, price_cents int, quantity int)
tickets                (id uuid PK, tier_id FK→ticket_tiers, buyer_id FK→users,
                         payment_id FK→payments, checked_in_at timestamptz)
reviews                (id uuid PK, program_id FK→programs, student_id FK→users,
                         rating int, body text)
notifications          (id uuid PK, user_id FK→users, type text,
                         channel notification_channel enum, payload jsonb,
                         read_at timestamptz, sent_at timestamptz)
notification_prefs     (user_id FK→users, category text, channel notification_channel enum,
                         enabled bool)
audit_logs             (id uuid PK, actor_id FK→users, action text, target_type text,
                         target_id uuid, metadata jsonb, created_at timestamptz)
roles                  (id uuid PK, name text, permissions jsonb)
```

### 2.2 Indexing Priorities

```sql
-- Prevent duplicate enrollment
CREATE UNIQUE INDEX enrollments_program_student_idx ON enrollments(program_id, student_id);
-- Prevent double-processing webhooks
CREATE UNIQUE INDEX payments_idempotency_key_idx ON payments(idempotency_key);
-- Prevent duplicate progress rows
CREATE UNIQUE INDEX progress_student_lesson_idx ON progress(student_id, lesson_id);
-- Feed queries
CREATE INDEX discussions_mentorship_created_idx ON discussions(mentorship_id, created_at DESC);
-- Booking queries
CREATE INDEX availability_mentor_start_idx ON availability_slots(mentor_id, start_time);
-- Public verification lookups
CREATE UNIQUE INDEX certificates_verify_code_idx ON certificates(verify_code);
```

### 2.3 RLS Posture

**Default-deny.** Every table has RLS enabled from migration day one. Policies are written in the same loop as the feature that exposes the data — never deferred.

---

## Part 3 — Roadmap: 48 Loops

### Stage A — Foundation (Loops 0–5) ← CURRENT
0. Vision Alignment · 1. Repo & Environment Setup · 2. Design System · 3. Database Schema Migration · 4. Auth · 5. Role-Based Navigation Shell

### Stage B — Identity (Loops 6–9)
6. Mentor Profile + Verification · 7. Student Profile · 8. Public Mentor Directory (Next.js) · 9. Admin: User & Verification Management

### Stage C — Core Product (Loops 10–17)
10. Programs CRUD · 11. Cohort Scheduling · 12. Enrollment + Capacity Logic · 13. Payments Core · 14. Payment Webhooks + Reconciliation · 15. Payouts · 16. Coupons/Discounts · 17. Refunds

### Stage D — Learning (Loops 18–24)
18. Modules/Lessons CRUD · 19. File Upload Pipeline (R2) · 20. Assignments · 21. Quizzes · 22. Progress Tracking · 23. Certificates · 24. Student Dashboard

### Stage E — Community & Live (Loops 25–30)
25. Discussions/Comments (realtime) · 26. Moderation + Reporting · 27. Prayer Room · 28. Booking/Availability · 29. Live Sessions (Jitsi) · 30. Session Recording Pipeline

### Stage F — Commerce & Growth (Loops 31–35)
31. Digital Store · 32. Events + Ticketing · 33. Reviews/Ratings · 34. Notifications Engine · 35. Notification Preference Center

### Stage G — Intelligence (Loops 36–41)
36. Analytics: Mentor-facing · 37. Analytics: Admin-facing · 38. Audit Logging · 39. AI Disciple Assistant (RAG) · 40. AI Study Companion · 41. AI Prayer Assistant + Sermon Search

### Stage H — Production Readiness (Loops 42–47)
42. Security Hardening · 43. Performance Pass · 44. Accessibility Pass · 45. SEO Pass · 46. CI/CD + Docker · 47. Monitoring, Logging, Rollback

---

## Part 4 — MVP Scope

**MVP = Loops 0–24 + Loop 34**

A mentor can create a program → students discover and enroll → students pay via Paystack/Flutterwave/Stripe → content delivered (video/audio/PDF with drip) → assignments submitted → certificates issued → basic push notifications sent.

---

## Part 5 — Security Baseline

- RBAC guard + ownership guard on every NestJS route
- RLS as second line of defense at DB level
- Audit log on every admin/mentor destructive action
- Rate limiting on auth + payment endpoints
- No secrets in git history (pre-commit scanner enforced)
- Signed URLs for all R2 file access (never public bucket URLs)

---

## Part 6 — Scaling Plan

| Stage | Users | Strategy |
|---|---|---|
| MVP | 100–10k | Current modular monolith, Supabase free/pro, no changes |
| V2 | 10k–100k | Read replicas, CDN for R2, extract payments + AI if load diverges |
| V3 | 100k–1M | Horizontal NestJS scaling, BullMQ/Redis queue replacing in-process emitter |
| V4 | 1M–10M | Full microservices extraction for payments, live-sessions, AI; multi-region |

---

*Read this document before starting any loop. Module boundaries are non-negotiable.*
