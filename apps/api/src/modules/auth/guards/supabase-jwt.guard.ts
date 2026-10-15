import {
  Injectable,
  CanActivate,
  ExecutionContext,
  UnauthorizedException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import jwt from 'jsonwebtoken';
import { JwksClient } from 'jwks-rsa';

@Injectable()
export class SupabaseJwtGuard implements CanActivate {
  private jwksClientInstance: JwksClient;

  constructor(private readonly configService: ConfigService) {
    const supabaseUrl = this.configService.get<string>('SUPABASE_URL', '');
    this.jwksClientInstance = new JwksClient({
      jwksUri: `${supabaseUrl}/auth/v1/jwks`,
      cache: true,
      rateLimit: true,
      jwksRequestsPerMinute: 10,
    });
  }

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const request = context.switchToHttp().getRequest();
    const authHeader = request.headers.authorization;

    if (!authHeader || typeof authHeader !== 'string' || !authHeader.startsWith('Bearer ')) {
      throw new UnauthorizedException('Missing or invalid Authorization header');
    }

    const parts = authHeader.split(' ');
    if (parts.length !== 2 || !parts[1]) {
      throw new UnauthorizedException('Missing or invalid Authorization header');
    }
    const token = parts[1];

    try {
      const decodedToken = await this.verifyJwtToken(token);
      request.user = decodedToken;
      return true;
    } catch (error) {
      throw new UnauthorizedException('Malformed, invalid, or expired JWT token');
    }
  }

  private verifyJwtToken(token: string): Promise<any> {
    return new Promise((resolve, reject) => {
      const expectedIssuer =
        this.configService.get<string>('SUPABASE_JWT_ISS') ||
        this.configService.get<string>('SUPABASE_JWT_ISSUER') ||
        undefined;
      const expectedAudience =
        this.configService.get<string>('SUPABASE_JWT_AUD') ||
        this.configService.get<string>('SUPABASE_JWT_AUDIENCE') ||
        undefined;
      jwt.verify(
        token,
        (header: jwt.JwtHeader, callback: jwt.SigningKeyCallback) => {
          if (!header || !header.kid) {
            return callback(new Error('Missing key id (kid) in token header'));
          }
          this.jwksClientInstance.getSigningKey(header.kid, (err, key) => {
            if (err) {
              return callback(err);
            }
            const signingKey = key?.getPublicKey();
            if (!signingKey) {
              return callback(new Error('Unable to resolve signing key'));
            }
            callback(null, signingKey);
          });
        },
        {
          algorithms: ['RS256'],
          ...(expectedIssuer ? { issuer: expectedIssuer } : {}),
          ...(expectedAudience ? { audience: expectedAudience } : {}),
        },
        (err: Error | null, decoded: any) => {
          if (err) {
            return reject(err);
          }
          resolve(decoded);
        },
      );
    });
  }
}
