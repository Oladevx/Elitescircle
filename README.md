# ElitesCircle

A full-stack Christian discipleship and mentorship platform.

**Stack:** Flutter (Android/iOS/Web) · NestJS · Next.js · Supabase · Cloudflare R2 · Paystack/Flutterwave/Stripe

## Repository Structure

```
apps/
  api/          ← NestJS modular monolith (backend API)
  web/          ← Next.js (marketing site, SEO, public mentor profiles)
  app/          ← Flutter (Android + iOS + Web — the product)
packages/
  shared_models/ ← TypeScript + Dart model types kept in sync
docs/
  architecture.md  ← READ THIS FIRST (canonical engineering blueprint)
  er-diagram.md    ← Database ER diagram
```

## Prerequisites

- Node.js 20+ (LTS)
- pnpm 9+
- Flutter 3.44+ (stable channel)
- Dart 3.12+
- Supabase CLI
- Firebase CLI (for Flutter web deploy)

## Getting Started

```bash
# Install JS dependencies
pnpm install

# Start NestJS API
cd apps/api && pnpm run start:dev

# Start Next.js
cd apps/web && pnpm run dev

# Start Flutter (web)
cd apps/app && flutter run -d chrome

# Start Flutter (Android)
cd apps/app && flutter run -d android

# Start Flutter (iOS)
cd apps/app && flutter run -d ios
```

## Environment Setup

Copy `.env.example` to `.env` in each app directory and fill in your values.
**Never commit `.env` files.**

### Flutter app

Supabase credentials are injected at build time — there are no baked-in defaults:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-anon-key
```

## Security Notes

- Payment webhooks (Paystack HMAC-SHA512, Stripe v1 signatures) are verified against
  the **raw request body bytes**; set `PAYSTACK_SECRET_KEY`, `STRIPE_WEBHOOK_SECRET`,
  and `FLUTTERWAVE_SECRET_HASH` or those providers' webhooks fail closed.
- Admin routes (`analytics/admin`, `audit-logs`, `admin/reports`, `security/events`)
  require both a valid JWT and an admin role re-verified against `users.role_primary`.
- Mobile sessions persist via `flutter_secure_storage` (Keychain / Keystore),
  not plain SharedPreferences.
- If you have deployed earlier versions: rotate the LiveKit API credentials that were
  previously hardcoded in `livekit.service.ts`.

## Architecture

See [docs/architecture.md](docs/architecture.md) for the full engineering blueprint, including:
- System design decisions and tradeoffs
- Service boundaries and module structure
- Database schema
- Core workflow diagrams
- 48-loop build roadmap

## Build Status

| App | Status |
|---|---|
| API (`apps/api`) | Implemented — 40 feature modules (~8k lines), payments/webhooks/AI/analytics live |
| Web (`apps/web`) | Scaffolded — Next.js SEO shell (metadata/mentors/programs/verify pages) |
| App (`apps/app`) | Implemented — Flutter web/mobile product with landing, dashboards, admin, live video |

## Loop Progress

- [x] Loop 0 — Vision Alignment
- [x] Loop 1 — Repo & Environment Setup
- [x] Loop 2 — Design System
- [x] Loop 3 — Database Schema (API module layer)
- [x] Loop 4 — Authentication
- [x] Loop 5 — Navigation Shells
- [x] Loop 6 — Mentor Profile + Verification
- [x] Loop 7 — Student Profile
- [x] Loop 8 — Public Mentor Directory
- [x] Loop 9 — Admin: User & Verification Management
- [x] Loop 10 — Programs CRUD
- [x] Loop 11 — Cohort Scheduling
- [x] Loop 12 — Enrollment + Capacity Logic
- [x] Loop 13 — Payments Core
- [x] Loop 14 — Payment Webhooks + Reconciliation
- [x] Loop 15 — Payouts
- [x] Loop 16 — Coupons/Discounts
- [x] Loop 17 — Refunds
- [x] Loop 18 — Modules/Lessons CRUD
- [x] Loop 19 — File Upload Pipeline (R2)
- [x] Loop 20 — Assignments
- [x] Loop 21 — Quizzes
- [x] Loop 22 — Progress Tracking
- [x] Loop 23 — Certificates
- [x] Loop 24 — Student Dashboard
- [x] Loop 25 — Discussions/Comments
- [x] Loop 26 — Moderation + Reporting
- [x] Loop 27 — Prayer Room
- [x] Loop 28 — Booking/Availability
- [x] Loop 29 — Live Sessions (Jitsi)
- [x] Loop 30 — Session Recording
- [x] Loop 31 — Digital Store
- [x] Loop 32 — Events + Ticketing
- [x] Loop 33 — Reviews/Ratings
- [x] Loop 34 — Notifications Engine
- [x] Loop 35 — Notification Preference Center
- [x] Loop 36 — Analytics: Mentor-facing
- [x] Loop 37 — Analytics: Admin-facing
- [x] Loop 38 — Audit Logging
- [x] Loop 39 — AI Disciple Assistant (RAG)
- [x] Loop 40 — AI Study Companion
- [x] Loop 41 — AI Prayer Assistant + Sermon Search
- [ ] Loop 42 — Security Hardening ← IN PROGRESS (webhook signature verification, RBAC guards, secure session storage, env validation landed)
- [ ] Loop 43 — Performance Pass
- [ ] Loop 44 — Accessibility Pass
- [x] Loop 45 — SEO Pass
- [x] Loop 46 — CI/CD + Docker
- [x] Loop 47 — Monitoring, Logging, Rollback
