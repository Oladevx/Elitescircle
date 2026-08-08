import { Body, Controller, Post } from '@nestjs/common';
import { ApiOperation, ApiTags } from '@nestjs/swagger';
import { ContactService } from './contact.service';
import { CreateInquiryDto } from './dto/create-inquiry.dto';

@ApiTags('contact')
@Controller('contact')
export class ContactController {
  constructor(private readonly contactService: ContactService) {}

  @Post('inquiries')
  @ApiOperation({ summary: 'Public contact/inquiry form submission' })
  async submitInquiry(@Body() dto: CreateInquiryDto) {
    return this.contactService.submitInquiry(dto);
  }
}
