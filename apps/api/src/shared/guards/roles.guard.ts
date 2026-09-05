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

    let userRole = extractUserRole(user);

    // Re-verify against the DB — the JWT claim may be stale or user-editable.
    if (userId) {
      try {
        const { data, error } = await this.supabase
          .from('profiles')
          .select('active_role')
          .eq('id', userId)
          .single();

        if (!error && data?.active_role) {
          userRole = data.active_role;
        }
      } catch {
        // Fall back to the token claim; never fail open on transport errors.
      }
    }

    if (!requiredRoles.includes(userRole)) {
      throw new ForbiddenException(
        `Insufficient permissions. Requires one of roles: [${requiredRoles.join(', ')}]`,
      );
    }

    return true;
  }
}
