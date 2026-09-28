const REQUIRED_IN_PRODUCTION = [
  'SUPABASE_URL',
  'SUPABASE_ANON_KEY',
  'SUPABASE_SERVICE_ROLE_KEY',
  'PAYSTACK_SECRET_KEY',
  'STRIPE_WEBHOOK_SECRET',
  'FLUTTERWAVE_SECRET_HASH',
  'SUPABASE_WEBHOOK_SECRET',
];

/**
 * Fail-fast environment validation. Runs on boot via ConfigModule's `validate`
 * hook: throws (crashing startup) when critical configuration is missing or
 * obviously malformed, instead of letting services silently construct empty
 * clients that fail at first request.
 */
export function validateEnv(config: Record<string, any>): Record<string, any> {
  const errors: string[] = [];
  const nodeEnv = config.NODE_ENV ?? 'development';
  const isProd = nodeEnv === 'production';

  for (const key of REQUIRED_IN_PRODUCTION) {
    if (!config[key] || String(config[key]).trim() === '') {
      // In non-production, only warn so local/dev setups can still boot.
      if (isProd) {
        errors.push(`Missing required environment variable: ${key}`);
      }
      continue;
    }
    if (
      /YOUR-|your-|changeme|placeholder/i.test(String(config[key])) ||
      String(config[key]) === 'https://your-project.supabase.co'
    ) {
      errors.push(`Environment variable ${key} still contains its placeholder value`);
    }
  }

  if (isProd && config.CORS_ALLOWED_ORIGINS) {
    const origins = String(config.CORS_ALLOWED_ORIGINS).split(',').map((o) => o.trim());
    if (origins.includes('*')) {
      errors.push('CORS_ALLOWED_ORIGINS must not contain "*" in production');
    }
  }

  // Live sessions & calls (LiveKit tokens + Jitsi fallback) — warn, not fail,
  // so deployments that don't use live features can still boot.
  const livekitVars = ['LIVEKIT_API_KEY', 'LIVEKIT_API_SECRET', 'LIVEKIT_URL'];
  const missingLivekit = livekitVars.filter((k) => !config[k] || String(config[k]).trim() === '');
  if (missingLivekit.length > 0) {
    console.warn(
      `[env] Missing LiveKit configuration: ${missingLivekit.join(', ')} — live sessions and voice calls will be unavailable.`,
    );
  }

  // Signed URL HMAC secret — optional for backwards compat, but warn loudly
  // in production since missing secret disables signed-token verification.
  if (!config.SIGNED_URL_SECRET || String(config.SIGNED_URL_SECRET).trim() === '') {
    const msg =
      '[env] SIGNED_URL_SECRET is not set — signed download/recording URLs fall back to SUPABASE_JWT_SECRET or fail closed.';
    if (isProd) {
      console.warn(`${msg} Set SIGNED_URL_SECRET in production.`);
    } else {
      console.warn(msg);
    }
  }

  if (errors.length > 0) {
    throw new Error(
      `Environment validation failed:\n  - ${errors.join('\n  - ')}`,
    );
  }

  return config;
}
