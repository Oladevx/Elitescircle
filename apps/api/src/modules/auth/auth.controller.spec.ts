import { UnauthorizedException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { AuthController } from './auth.controller';
import { AuthService } from './auth.service';

describe('AuthController', () => {
  let controller: AuthController;
  let authService: Partial<AuthService>;
  let configService: any;

  beforeEach(() => {
    authService = {
      syncUser: jest.fn().mockResolvedValue({ id: 'usr-1', synced: true }),
      getCurrentUser: jest.fn().mockResolvedValue({ id: 'usr-1', email: 'test@elitescircle.com', role: 'student' }),
    };

    configService = {
      get: jest.fn().mockImplementation((key: string, defaultVal?: any) => {
        if (key === 'SUPABASE_WEBHOOK_SECRET') return 'super_secret_webhook_key_123';
        return defaultVal;
      }),
    };

    controller = new AuthController(authService as AuthService, configService as ConfigService);
  });

  describe('syncUser Webhook Security', () => {
    it('should throw UnauthorizedException if webhook secret header is missing or empty', async () => {
      await expect(
        controller.syncUser({ id: 'usr-1', email: 'test@elitescircle.com', event: 'USER_CREATED' } as any, ''),
      ).rejects.toThrow(UnauthorizedException);
    });

    it('should throw UnauthorizedException if webhook secret header does not match expected', async () => {
      await expect(
        controller.syncUser({ id: 'usr-1', email: 'test@elitescircle.com', event: 'USER_CREATED' } as any, 'wrong_secret'),
      ).rejects.toThrow(UnauthorizedException);
    });

    it('should call authService.syncUser when secret is valid', async () => {
      const dto = { id: 'usr-1', email: 'test@elitescircle.com', event: 'USER_CREATED' } as any;
      const result = await controller.syncUser(dto, 'super_secret_webhook_key_123');

      expect(authService.syncUser).toHaveBeenCalledWith(dto);
      expect(result).toEqual({ id: 'usr-1', synced: true });
    });
  });

  describe('getMe', () => {
    it('should return profile for authenticated user sub', async () => {
      const req = { user: { sub: 'usr-1' } };
      const profile = await controller.getMe(req);

      expect(authService.getCurrentUser).toHaveBeenCalledWith('usr-1');
      expect(profile.email).toBe('test@elitescircle.com');
    });
  });
});
