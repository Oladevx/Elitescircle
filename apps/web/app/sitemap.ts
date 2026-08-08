import { MetadataRoute } from 'next';

export default async function sitemap(): Promise<MetadataRoute.Sitemap> {
  const baseUrl = 'https://elitescircle.web.app';

  // Static routes
  const staticRoutes: MetadataRoute.Sitemap = [
    {
      url: baseUrl,
      lastModified: new Date(),
      changeFrequency: 'daily',
      priority: 1.0,
    },
    {
      url: `${baseUrl}/mentors`,
      lastModified: new Date(),
      changeFrequency: 'daily',
      priority: 0.9,
    },
  ];

  // Dynamic verified mentor slugs (in production fetched from Supabase directly)
  const verifiedMentorSlugs = ['pastor-david-okon', 'dr-elizabeth-mensah'];

  const mentorRoutes: MetadataRoute.Sitemap = verifiedMentorSlugs.map((slug) => ({
    url: `${baseUrl}/mentors/${slug}`,
    lastModified: new Date(),
    changeFrequency: 'weekly',
    priority: 0.8,
  }));

  return [...staticRoutes, ...mentorRoutes];
}
