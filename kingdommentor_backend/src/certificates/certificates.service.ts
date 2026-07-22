import { Injectable, BadRequestException, NotFoundException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';

@Injectable()
export class CertificatesService {
  private supabase: SupabaseClient;

  constructor(private configService: ConfigService) {
    const url = this.configService.get<string>('SUPABASE_URL') || 'https://placeholder.supabase.co';
    const serviceKey = this.configService.get<string>('SUPABASE_SERVICE_ROLE_KEY') || 'placeholder-service-key';
    this.supabase = createClient(url, serviceKey);
  }

  async verifyCertificate(code: string) {
    const { data: cert, error } = await this.supabase
      .from('certificates')
      .select('*')
      .eq('verification_code', code.toUpperCase())
      .maybeSingle();

    if (error || !cert) {
      throw new NotFoundException('Certificate code not found or invalid');
    }

    return {
      isValid: cert.status === 'issued',
      verificationCode: cert.verification_code,
      studentName: cert.student_name_snapshot,
      programTitle: cert.program_title_snapshot,
      mentorName: cert.mentor_name_snapshot,
      mentorTitle: cert.mentor_title_snapshot,
      issuedAt: cert.issued_at,
      status: cert.status,
      revokedReason: cert.revoked_reason,
      pdfUrl: cert.pdf_url,
    };
  }

  async renderPdf(code: string) {
    const cert = await this.verifyCertificate(code);
    return {
      pdfUrl: cert.pdfUrl,
      downloadFilename: `Kingdom_Certificate_${cert.verificationCode}.pdf`,
    };
  }
}
