import {
  Injectable,
  Logger,
  BadRequestException,
  NotFoundException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';

@Injectable()
export class CertificatesService {
  private readonly logger = new Logger(CertificatesService.name);
  private supabase: SupabaseClient;

  constructor(private readonly configService: ConfigService) {
    const supabaseUrl = this.configService.get<string>('SUPABASE_URL', '');
    const serviceRoleKey = this.configService.get<string>(
      'SUPABASE_SERVICE_ROLE_KEY',
      '',
    );
    this.supabase = createClient(supabaseUrl, serviceRoleKey);
  }

  async issueCertificate(studentId: string, programId: string): Promise<any> {
    // 1. Check if certificate already issued (IMMUTABLE PRESERVATION RULE)
    const { data: existingCert } = await this.supabase
      .from('certificates')
      .select('*')
      .eq('student_id', studentId)
      .eq('program_id', programId)
      .single();

    if (existingCert) {
      this.logger.log(`Certificate already exists for student ${studentId} in program ${programId}`);
      return existingCert;
    }

    // 2. Check program completion percentage
    const { data: pctData, error: pctError } = await this.supabase.rpc(
      'get_program_completion_percentage',
      {
        p_student_id: studentId,
        p_program_id: programId,
      },
    );

    const completionPercentage = pctError ? 0 : pctData || 0;

    if (completionPercentage < 100) {
      throw new BadRequestException(
        `Program completion is currently at ${completionPercentage}%. 100% completion is required to issue a certificate.`,
      );
    }

    // 3. Fetch student, program, and mentor metadata for certificate document
    const { data: student } = await this.supabase.from('profiles').select('display_name').eq('id', studentId).single();
    const { data: program } = await this.supabase.from('programs').select('title, mentor_id').eq('id', programId).single();
    const { data: mentor } = await this.supabase.from('profiles').select('display_name').eq('id', program?.mentor_id).single();

    const studentName = student?.display_name || 'Student';
    const programTitle = program?.title || 'Mentorship Program';
    const mentorName = mentor?.display_name || 'Elites Circle';

    // 4. Generate unique 12-character verify code (e.g. EC-2026-A1B2C3)
    const randomHex = Math.random().toString(36).substring(2, 8).toUpperCase();
    const verifyCode = `EC-${new Date().getFullYear()}-${randomHex}`;

    const r2AccountId = this.configService.get<string>('R2_ACCOUNT_ID');
    if (!r2AccountId) {
      throw new BadRequestException('R2 storage is not configured for this deployment.');
    }
    const bucketName = this.configService.get<string>('R2_BUCKET_NAME', 'elitescircle-media');
    const pdfUrl = `https://${r2AccountId}.r2.cloudflarestorage.com/${bucketName}/certificates/${verifyCode}.pdf`;

    // 5. Create immutable certificate record
    const { data: certificate, error: insertError } = await this.supabase
      .from('certificates')
      .insert({
        student_id: studentId,
        program_id: programId,
        verify_code: verifyCode,
        pdf_url: pdfUrl,
        student_name: studentName,
        mentor_name: mentorName,
        program_title: programTitle,
        issued_at: new Date().toISOString(),
      })
      .select()
      .single();

    if (insertError) {
      throw new BadRequestException(`Failed to issue certificate: ${insertError.message}`);
    }

    this.logger.log(`Issued certificate ${certificate.id} (${verifyCode}) to student ${studentId}`);
    return certificate;
  }

  async getMyCertificates(studentId: string, pagination?: { page?: number; limit?: number }): Promise<any[]> {
    const limit = Math.min(Math.max(Number(pagination?.limit) || 20, 1), 100);
    const page = Math.max(Number(pagination?.page) || 1, 1);
    const from = (page - 1) * limit;
    const { data, error } = await this.supabase
      .from('certificates')
      .select('*')
      .eq('student_id', studentId)
      .order('issued_at', { ascending: false })
      .range(from, from + limit - 1);

    if (error) {
      throw new BadRequestException(`Failed to fetch certificates: ${error.message}`);
    }

    return data || [];
  }

  async verifyCertificateByCode(verifyCode: string): Promise<any> {
    const cleanCode = verifyCode.trim().toUpperCase();

    const { data: cert, error } = await this.supabase
      .from('certificates')
      .select('*')
      .eq('verify_code', cleanCode)
      .single();

    if (error || !cert) {
      throw new NotFoundException(`Invalid or unverified certificate code '${verifyCode}'`);
    }

    return {
      isValid: true,
      verifyCode: cert.verify_code,
      studentName: cert.student_name,
      mentorName: cert.mentor_name,
      programTitle: cert.program_title,
      issuedAt: cert.issued_at,
      pdfUrl: cert.pdf_url,
      issuer: 'ElitesCircle Leadership Academy',
    };
  }
}
