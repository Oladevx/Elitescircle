import { Injectable } from '@nestjs/common';

@Injectable()
export class SeoService {
  async getSitemapXml(): Promise<string> {
    const baseUrl = process.env.SITE_BASE_URL || 'https://elitescircle.web.app';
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
    const baseUrl = process.env.SITE_BASE_URL || 'https://elitescircle.web.app';
    return `User-agent: *
Allow: /
Disallow: /admin/
Disallow: /student/dashboard
Sitemap: ${baseUrl}/sitemap.xml`;
  }

  async getPageMetadata(pagePath: string) {
    const baseUrl =
      process.env.SITE_BASE_URL || 'https://elitescircle.web.app';
    // TODO: integrate real rich-results validation and Core Web Vitals collection
    // (Search Console / CrUX). Until then report not_implemented, never fake Good scores.
    return {
      status: 'not_implemented',
      path: pagePath,
      title: 'ElitesCircle — Christian Discipleship & Mentorship Platform',
      description:
        'Verified 1-on-1 and cohort mentorship connecting senior pastors, founders, and leaders with trusted Kingdom mentors.',
      ogImage: `${baseUrl}/assets/og_banner.png`,
      jsonLd: {
        '@context': 'https://schema.org',
        '@type': 'EducationalOrganization',
        name: 'ElitesCircle Platform',
        url: baseUrl,
        logo: `${baseUrl}/assets/logo.png`,
        sameAs: ['https://twitter.com/elitescircle', 'https://linkedin.com/company/elitescircle'],
      },
      richResultsValidated: null,
      coreWebVitals: null,
    };
  }
}
