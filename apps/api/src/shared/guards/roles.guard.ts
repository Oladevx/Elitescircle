import {
  Injectable,
  CanActivate,
  ExecutionContext,
  ForbiddenException,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';
import { ROLES_KEY } from '../decorators/roles.decorator';
import { extractUserRole } from '../auth/get-user-role';

/**
 * Role-based access control guard.
 *
 * The role is resolved from the verified JWT first (app_metadata preferred),
 * then re-verified against `users.role_primary` in the database. Because JWT
 * metadata can go stale (or be user-editable in Supabase), the database row is
 * the source of truth for privilege decisions.
 */
@Injectable()
export class RolesGuard implements CanActivate {
  private readonly supabase: SupabaseClient;

  constructor(
    private reflector: Reflector,
    configService: ConfigService,
  ) {
    const supabaseUrl = configService.get<string>('SUPABASE_URL', '');
    const serviceRoleKey = configService.get<string>('SUPABASE_SERVICE_ROLE_KEY', '');
    this.supabase = createClient(supabaseUrl, serviceRoleKey);
  }

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const requiredRoles = this.reflector.getAllAndOverride<string[]>(
      ROLES_KEY,
      [context.getHandler(), context.getClass()],
    );

    if (!requiredRoles || requiredRoles.length === 0) {
      return true;
    }

    const request = context.switchToHttp().getRequest();
    const user = request.user;
    const userId: string | undefined = user?.sub ?? user?.id;

    if (!userId) {
      throw new ForbiddenException('Insufficient permissions. Requires one of roles: [' + requiredRoles.join(', ') + ']');
    }

    let userRole = extractUserRole(user);

    // Re-verify against the DB — the JWT claim may be stale or user-editable.
    // Fail closed: on DB miss/error, deny access (never fall back to user_metadata).
    try {
      const { data, error } = await this.supabase
        .from('users')
        .select('role_primary')
        .eq('id', userId)
        .single();

      if (error || !data?.role_primary) {
        throw new ForbiddenException('Insufficient permissions. Role could not be verified.');
      }
      userRole = data.role_primary;
    } catch (err: any) {
      if (err instanceof ForbiddenException) throw err;
      throw new ForbiddenException('Insufficient permissions. Role could not be verified.');
    }

    if (!requiredRoles.includes(userRole)) {
      throw new ForbiddenException(
        `Insufficient permissions. Requires one of roles: [${requiredRoles.join(', ')}]`,
      );
    }

    return true;
  }
}
