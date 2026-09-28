# ElitesCircle Deployment Setup

## Supabase

The canonical schema is `supabase/master_schema.sql`. It is a clean-reset
schema and contains `DROP TABLE` statements, so back up an existing project
before running it.

The contact form table is also available as
`supabase/migrations/00054_contact_inquiries.sql`.

The migration directory contains historical consolidated schema snapshots as
well as numbered migrations. Do not run every SQL file blindly on an existing
project. Use the master schema for a clean project, or apply only the missing
numbered migration to an already-initialized project.

Required API variables:

```text
SUPABASE_URL=https://<project-ref>.supabase.co
SUPABASE_ANON_KEY=<anon-key>
SUPABASE_SERVICE_ROLE_KEY=<service-role-key>
SUPABASE_JWT_SECRET=<jwt-secret-if-used-by-auth>
```

Never put `SUPABASE_SERVICE_ROLE_KEY` in Flutter, Next.js client code, Git, or
Firebase Hosting assets.

## API Hosting (Render.com)

The live API is deployed at:

```text
https://elitescircle-api.onrender.com/api/v1
```

If the service shows a 503 error, it usually means required environment variables
are missing or the service is still waking up on Render's free tier.

Add these environment variables in the Render Dashboard for `elitescircle-api`:

```text
SUPABASE_URL=https://<project-ref>.supabase.co
SUPABASE_ANON_KEY=<anon-key>
SUPABASE_SERVICE_ROLE_KEY=<your-service-role-key>
SUPABASE_JWT_SECRET=<your-jwt-secret>
CORS_ALLOWED_ORIGINS=https://elitescircle.web.app,https://elitescircle.firebaseapp.com
PAYSTACK_SECRET_KEY=<your-paystack-secret>
PLATFORM_FEE_PERCENT=10
```

Then click **Manual Deploy** → **Deploy latest commit** in Render.

Alternatively, build and run locally with Docker:

```text
docker build -t elitescircle-api ./apps/api
docker run -p 10000:10000 --env-file apps/api/.env elitescircle-api
```

The container listens on `PORT` (10000 on Render/Docker). `NESTJS_PORT` is only
a local-dev fallback when `PORT` is unset (see `apps/api/src/main.ts`).

The API must expose:

```text
https://<api-host>/api/v1
```

## GitHub Actions Secrets

Add these repository secrets before pushing a production build:

```text
SUPABASE_URL
SUPABASE_ANON_KEY
API_BASE_URL
FIREBASE_SERVICE_ACCOUNT_ELITESCIRCLE
```

`API_BASE_URL` must include `/api/v1`, for example:

```text
https://api.example.com/api/v1
```

## Web Configuration (Flutter Web)

The Flutter web app reads `API_BASE_URL` via `--dart-define` (see CI). It must
include `/api/v1`. Certificate verification is served by the Flutter
`/verify-certificate/:id` route — there is no separate Next.js app.

## Security

If a service-role key or payment secret has been shared outside the secret
manager, revoke it and issue a replacement before deploying.
