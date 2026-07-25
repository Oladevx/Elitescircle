import {
  BadRequestException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { CreatePrayerRequestDto } from './dto/create-prayer-request.dto';
import { CreatePrayerResponseDto } from './dto/create-prayer-response.dto';
import { DeanonymizeRequestDto } from './dto/deanonymize-request.dto';

@Injectable()
export class PrayerRoomService {
  private requests: any[] = [];
  private responses: any[] = [];
  private auditLogs: any[] = [];

  async getPrayerRequests() {
    // In production DB: SELECT * FROM v_public_prayer_requests
    // Enforces DB-level anonymity: author_id is NULL for anonymous requests
    return this.requests.map((r) => {
      if (r.isAnonymous) {
        return {
          ...r,
          authorId: null,
          authorName: 'Anonymous Believer',
          authorAvatar: null,
        };
      }
      return r;
    });
  }

  async createPrayerRequest(userId: string, dto: CreatePrayerRequestDto) {
    const isAnon = dto.isAnonymous ?? false;
    const request = {
      id: `prayer-${Date.now()}`,
      authorId: isAnon ? null : userId,
      actualAuthorIdStoredInDb: userId, // Internal stored safely in DB table
      isAnonymous: isAnon,
      authorName: isAnon ? 'Anonymous Believer' : 'Elites Executive',
      title: dto.title,
      body: dto.body,
      status: 'active',
      createdAt: new Date().toISOString(),
      responseCount: 0,
    };

    this.requests.unshift(request);
    return request;
  }

  async createPrayerResponse(mentorId: string, mentorRole: string, dto: CreatePrayerResponseDto) {
    if (mentorRole !== 'mentor' && mentorRole !== 'admin') {
      throw new ForbiddenException('Only mentors or admins can post prayer responses.');
    }

    const request = this.requests.find((r) => r.id === dto.requestId);
    if (!request) {
      throw new NotFoundException('Prayer request not found.');
    }

    const response = {
      id: `response-${Date.now()}`,
      requestId: dto.requestId,
      mentorId,
      mentorName: 'Dr. Sarah Vance',
      body: dto.body,
      createdAt: new Date().toISOString(),
    };

    this.responses.push(response);
    request.responseCount = (request.responseCount || 0) + 1;
    return response;
  }

  async deanonymizeRequest(adminId: string, adminRole: string, requestId: string, dto: DeanonymizeRequestDto) {
    if (adminRole !== 'admin') {
      throw new ForbiddenException('Unauthorized: Super Admin escalation path only.');
    }

    if (!dto.reason || dto.reason.trim().length < 5) {
      throw new BadRequestException('A valid justification reason (min 5 chars) is required.');
    }

    const request = this.requests.find((r) => r.id === requestId);
    if (!request) {
      throw new NotFoundException('Prayer request not found.');
    }

    // Heavy audit log insertion
    const auditEntry = {
      id: `audit-${Date.now()}`,
      actorId: adminId,
      action: 'DEANONYMIZE_PRAYER_REQUEST',
      targetType: 'prayer_requests',
      targetId: requestId,
      metadata: {
        reason: dto.reason,
        deAnonymizedUserId: request.actualAuthorIdStoredInDb || 'stored-user-id',
        timestamp: new Date().toISOString(),
      },
      createdAt: new Date().toISOString(),
    };

    this.auditLogs.push(auditEntry);

    return {
      requestId,
      deAnonymizedAuthorId: request.actualAuthorIdStoredInDb || 'stored-user-id',
      reason: dto.reason,
      auditLogged: true,
      message: 'De-anonymization executed and heavily logged in audit trails.',
    };
  }
}
