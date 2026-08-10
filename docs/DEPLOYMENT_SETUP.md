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

## API Hosting (Free on Render.com)

The repository includes a `render.yaml` Blueprint for 100% free deployment on **Render.com**:

1. Log into [Render.com](https://render.com) (free account, no credit card required).
2. Click **New +** -> **Blueprint**.
3. Connect your GitHub repository `https://github.com/pastrola1-cmd/Elitescircle`.
4. Render will automatically detect `render.yaml` and provision `elitescircle-api`.
5. Under Environment Variables in Render Dashboard, add your secrets (`SUPABASE_URL`, `SUPABASE_ANON_KEY`, `SUPABASE_SERVICE_ROLE_KEY`, `SUPABASE_JWT_SECRET`, `PAYSTACK_SECRET_KEY`).
6. Your public API URL will be: `https://elitescircle-api.onrender.com/api/v1`

Alternatively, build and run locally with Docker:

```text
docker build -t elitescircle-api ./apps/api
docker run -p 3000:3000 --env-file apps/api/.env elitescircle-api
```

The container listens on `PORT`, while local development can continue using
`NESTJS_PORT=3001`.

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

## Web Configuration

Set `NEXT_PUBLIC_API_URL` for the Next.js deployment to the same API base URL,
including `/api/v1`. This is required for certificate verification.

## Security

If a service-role key or payment secret has been shared outside the secret
manager, revoke it and issue a replacement before deploying.
