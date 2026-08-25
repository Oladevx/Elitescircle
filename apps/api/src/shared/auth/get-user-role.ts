import { Logger } from '@nestjs/common';

const logger = new Logger('UserRole');

/**
 * Extracts the caller's platform role from a verified Supabase JWT payload.
 *
 * Preference order:
 *  1. `app_metadata.role_primary` — only writable via the service-role/admin API,
 *     so this is trusted outright.
 *  2. `user_metadata.role_primary` — CAN be edited by end users through
 *     `auth.updateUser()` unless suppressed; treated as untrusted fallback.
 *
 * Callers enforcing privilege boundaries should pair this with
 * RolesGuard, which re-verifies the role against the database.
 */
export function extractUserRole(user: any): string {
  if (!user) return 'student';

  const appRole = user.app_metadata?.role_primary;
  if (typeof appRole === 'string' && appRole.length > 0) {
    return appRole;
  }

  const metaRole = user.user_metadata?.role_primary || user.role;
  if (typeof metaRole === 'string' && metaRole.length > 0) {
    logger.warn(
      `User ${user.sub ?? user.id ?? 'unknown'} has role "${metaRole}" from user-editable JWT metadata; treat as untrusted.`,
    );
    return metaRole;
  }

  return 'student';
}
