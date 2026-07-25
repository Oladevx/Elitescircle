import { Controller, Get, Header, Query } from '@nestjs/common';
import { SeoService } from './seo.service';

@Controller('seo')
export class SeoController {
  constructor(private readonly seoService: SeoService) {}

  @Get('sitemap.xml')
  @Header('Content-Type', 'text/xml')
  async getSitemapXml() {
    return this.seoService.getSitemapXml();
  }

  @Get('robots.txt')
  @Header('Content-Type', 'text/plain')
  async getRobotsTxt() {
    return this.seoService.getRobotsTxt();
  }

  @Get('metadata')
  async getPageMetadata(@Query('path') path: string = '/') {
    return this.seoService.getPageMetadata(path);
  }
}
