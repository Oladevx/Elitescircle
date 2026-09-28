import {
  Controller,
  Post,
  Get,
  Param,
  Query,
  UseGuards,
  Req,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { CertificatesService } from './certificates.service';
import { SupabaseJwtGuard } from '../auth/guards/supabase-jwt.guard';

@ApiTags('certificates')
@Controller('certificates')
export class CertificatesController {
  constructor(private readonly certificatesService: CertificatesService) {}

  @Post('program/:programId/issue')
  @UseGuards(SupabaseJwtGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Issue completion certificate upon 100% program completion' })
  async issueCertificate(@Req() req: any, @Param('programId') programId: string) {
    return this.certificatesService.issueCertificate(req.user.sub, programId);
  }

  @Get('my-certificates')
  @UseGuards(SupabaseJwtGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get earned certificates for logged-in student' })
  async getMyCertificates(@Req() req: any, @Query('page') page?: string, @Query('limit') limit?: string) {
    return this.certificatesService.getMyCertificates(req.user.sub, { page: Number(page), limit: Number(limit) });
  }

  // PUBLIC UNAUTHENTICATED VERIFICATION ENDPOINT
  @Get('verify/:code')
  @ApiOperation({ summary: 'Public unauthenticated certificate verification code lookup' })
  async verifyCertificate(@Param('code') code: string) {
    return this.certificatesService.verifyCertificateByCode(code);
  }
}
