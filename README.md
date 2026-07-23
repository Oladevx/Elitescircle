# KingdomMentor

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
| API (`apps/api`) | Scaffolded |
| Web (`apps/web`) | Scaffolded |
| App (`apps/app`) | Scaffolded |

## Loop Progress

- [x] Loop 0 — Vision Alignment
- [ ] Loop 1 — Repo & Environment Setup ← IN PROGRESS
- [ ] Loop 2 — Design System
- [ ] Loop 3 — Database Schema
- [ ] Loop 4 — Authentication
- [ ] Loop 5 — Navigation Shells
