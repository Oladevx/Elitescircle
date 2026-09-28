import { Test } from '@nestjs/testing';
import { ExecutionContext, ForbiddenException } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { ConfigService } from '@nestjs/config';
import { RolesGuard } from '../../../shared/guards/roles.guard';
import { ROLES_KEY } from '../../../shared/decorators/roles.decorator';

jest.mock('@supabase/supabase-js', () => ({
  createClient: jest.fn(() => ({
    from: jest.fn(() => ({
      select: jest.fn(() => ({
        eq: jest.fn(() => ({
          single: jest.fn(),
        })),
      })),
    })),
  })),
}));

const makeContext = (user: any): ExecutionContext =>
  ({
    getHandler: () => () => undefined,
    getClass: () => class {},
    switchToHttp: () => ({
      getRequest: () => ({ user }),
    }),
  }) as unknown as ExecutionContext;

describe('RolesGuard', () => {
  let guard: RolesGuard;
  const reflector = { getAllAndOverride: jest.fn() };
  const configService = { get: jest.fn(() => 'https://supabase.test') };

  const singleEqMock = (dbRole: string | null) => ({
    single: jest.fn().mockResolvedValue(
      dbRole === null ? { data: null, error: { message: 'not found' } } : { data: { role_primary: dbRole }, error: null },
    ),
  });

  beforeEach(async () => {
    const moduleRef = await Test.createTestingModule({
      providers: [
        RolesGuard,
        { provide: Reflector, useValue: reflector },
        { provide: ConfigService, useValue: configService },
      ],
    }).compile();
    guard = moduleRef.get(RolesGuard);
    // Reach into the private supabase client and stub the query chain.
    (guard as any).supabase = {
      from: jest.fn(() => ({
        select: jest.fn(() => ({
          eq: jest.fn(() => ({})),
        })),
      })),
    };
  });

  it('allows access when the database role matches a required role', async () => {
    reflector.getAllAndOverride.mockReturnValue(['admin']);

    const chain = singleEqMock('admin');
    (guard as any).supabase.from = () => ({
      select: () => ({ eq: () => chain }),
    });

    const user = { sub: 'u1', user_metadata: { role_primary: 'admin' } };

    await expect(guard.canActivate(makeContext(user))).resolves.toBe(true);
  });

  it('denies access when the database role is not among required roles', async () => {
    reflector.getAllAndOverride.mockReturnValue(['admin']);

    const chain = singleEqMock('student');
    (guard as any).supabase.from = () => ({
      select: () => ({ eq: () => chain }),
    });

    // Attacker forged role_primary in editable user metadata.
    const user = { sub: 'u2', user_metadata: { role_primary: 'admin' } };

    await expect(guard.canActivate(makeContext(user))).rejects.toThrow(ForbiddenException);
  });

  it('prefers app_metadata over user-editable metadata', async () => {
    reflector.getAllAndOverride.mockReturnValue(['mentor']);

    const chain = singleEqMock('mentor');
    (guard as any).supabase.from = () => ({
      select: () => ({ eq: () => chain }),
    });

    const user = {
      sub: 'u3',
      app_metadata: { role_primary: 'mentor' },
      user_metadata: { role_primary: 'admin' },
    };

    await expect(guard.canActivate(makeContext(user))).resolves.toBe(true);
  });

  it('fails closed on DB errors — never falls back to token claim', async () => {
    reflector.getAllAndOverride.mockReturnValue(['admin']);

    const chain = singleEqMock(null);
    (guard as any).supabase.from = () => ({
      select: () => ({ eq: () => chain }),
    });

    const studentClaim = { sub: 'u4', user_metadata: { role_primary: 'student' } };
    await expect(guard.canActivate(makeContext(studentClaim))).rejects.toThrow(ForbiddenException);

    const adminClaim = { sub: 'u5', user_metadata: { role_primary: 'admin' } };
    await expect(guard.canActivate(makeContext(adminClaim))).rejects.toThrow(ForbiddenException);
  });

  it('passes through when no roles are declared on the route', async () => {
    reflector.getAllAndOverride.mockReturnValue(undefined);
    await expect(guard.canActivate(makeContext({ sub: 'u6' }))).resolves.toBe(true);
    expect(reflector.getAllAndOverride).toHaveBeenCalledWith(ROLES_KEY, expect.anything());
  });
});
