import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';
import { CreateInquiryDto } from './dto/create-inquiry.dto';

@Injectable()
export class ContactService {
  private readonly logger = new Logger(ContactService.name);
  private readonly client: SupabaseClient | null = null;
  private readonly memoryStore: CreateInquiryDto[] = [];

  constructor(private readonly config: ConfigService) {
    const url = this.config.get<string>('SUPABASE_URL');
    const key = this.config.get<string>('SUPABASE_SERVICE_ROLE_KEY');
    if (url && key) {
      this.client = createClient(url, key, {
        auth: { persistSession: false },
      });
    } else {
      this.logger.warn(
        'Supabase credentials missing — contact inquiries will be stored in-memory only.',
      );
    }
  }

  async submitInquiry(dto: CreateInquiryDto) {
    const record = {
      name: dto.name.trim(),
      email: dto.email.trim().toLowerCase(),
      message: (dto.message ?? '').trim(),
      created_at: new Date().toISOString(),
    };

    if (this.client) {
      const { error } = await this.client
        .from('contact_inquiries')
        .insert([record]);
      if (error) {
        this.logger.error('Failed to persist contact inquiry', error.message);
        throw new Error('Could not submit your inquiry. Please try again later.');
      }
      return { success: true, id: undefined };
    }

    this.memoryStore.push(record);
    this.logger.log(`Inquiry stored in-memory from ${record.email}`);
    return { success: true, storedInMemory: true };
  }
}
