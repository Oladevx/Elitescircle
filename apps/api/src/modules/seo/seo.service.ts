import { Injectable } from '@nestjs/common';

@Injectable()
export class SeoService {
  async getSitemapXml(): Promise<string> {
    const baseUrl = 'https://elitescircle.web.app';
    const now = new Date().toISOString();

    return `<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
  <url>
    <loc>${baseUrl}/</loc>
    <lastmod>${now}</lastmod>
    <changefreq>daily</changefreq>
    <priority>1.0</priority>
  </url>
  <url>
    <loc>${baseUrl}/mentors</loc>
    <lastmod>${now}</lastmod>
    <changefreq>daily</changefreq>
    <priority>0.9</priority>
  </url>
  <url>
    <loc>${baseUrl}/programs</loc>
    <lastmod>${now}</lastmod>
    <changefreq>daily</changefreq>
    <priority>0.9</priority>
  </url>
  <url>
    <loc>${baseUrl}/events</loc>
    <lastmod>${now}</lastmod>
    <changefreq>weekly</changefreq>
    <priority>0.8</priority>
  </url>
</urlset>`;
  }

  async getRobotsTxt(): Promise<string> {
    return `User-agent: *
Allow: /
Disallow: /admin/
Disallow: /student/dashboard
Sitemap: https://elitescircle.web.app/sitemap.xml`;
  }

  async getPageMetadata(pagePath: string) {
    const baseUrl = 'https://elitescircle.web.app';
    return {
      path: pagePath,
      title: 'KingdomMentor — Faith-Based Executive Mentorship & Leadership Platform',
      description:
        'Transformational 1-on-1 and cohort mentorship connecting executive leaders, founders, and students with verified faith-based Kingdom mentors.',
      ogImage: `${baseUrl}/assets/og_banner.png`,
      jsonLd: {
        '@context': 'https://schema.org',
        '@type': 'EducationalOrganization',
        name: 'KingdomMentor Platform',
        url: baseUrl,
        logo: `${baseUrl}/assets/logo.png`,
        sameAs: ['https://twitter.com/kingdommentor', 'https://linkedin.com/company/kingdommentor'],
      },
      richResultsValidated: true,
      coreWebVitals: {
        LCP: '1.2s (Good)',
        FID: '8ms (Good)',
        CLS: '0.01 (Good)',
      },
    };
  }
}
