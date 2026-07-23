import { Metadata } from 'next';
import Link from 'next/link';
import { notFound } from 'next/navigation';

interface Props {
  params: Promise<{ slug: string }>;
}

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const { slug } = await params;
  const name = slug.replace(/-/g, ' ').replace(/\b\w/g, (c) => c.toUpperCase());

  return {
    title: `${name} | Verified Mentor on KingdomMentor`,
    description: `Learn more about ${name}'s mentorship programs, ministry background, and testimonials on KingdomMentor.`,
    openGraph: {
      title: `${name} — Christian Mentor`,
      description: `Verified Christian mentor on KingdomMentor platform.`,
    },
  };
}

export default async function MentorProfilePage({ params }: Props) {
  const { slug } = await params;
  const name = slug.replace(/-/g, ' ').replace(/\b\w/g, (c) => c.toUpperCase());

  // Schema.org Person JSON-LD
  const jsonLd = {
    '@context': 'https://schema.org',
    '@type': 'Person',
    name: name,
    jobTitle: 'Christian Mentor & Pastor',
    url: `https://kingdommentor.com/mentors/${slug}`,
  };

  return (
    <div className="max-w-4xl mx-auto px-4 py-12">
      <script
        type="application/ld+json"
        dangerouslySetInnerHTML={{ __html: JSON.stringify(jsonLd) }}
      />

      <Link
        href="/mentors"
        className="inline-flex items-center text-sm font-medium text-primary mb-8 hover:underline"
      >
        &larr; Back to Mentors Directory
      </Link>

      <div className="p-8 rounded-3xl border border-divider bg-surface shadow-sm mb-8">
        <div className="flex items-center gap-2 mb-4">
          <span className="px-3 py-1 text-xs font-semibold text-emerald-700 bg-emerald-100 rounded-full">
            Verified Mentor ✓
          </span>
        </div>
        <h1 className="text-4xl font-bold text-foreground mb-2">{name}</h1>
        <p className="text-lg font-medium text-secondary mb-6">
          Kingdom Mentorship & Pastoral Leadership
        </p>

        <h2 className="text-xl font-semibold mb-2">About Ministry</h2>
        <p className="text-gray-600 mb-8 leading-relaxed">
          Dedicated to equipping disciples and emerging leaders through biblical grounding, practical ministry coaching, and structured cohort accountability.
        </p>

        <div className="border-t border-divider pt-6 flex flex-col sm:flex-row items-center justify-between gap-4">
          <div>
            <p className="text-sm font-semibold text-foreground">
              Ready to enroll in a program with {name}?
            </p>
            <p className="text-xs text-gray-500">
              Sign up or log in to view active cohorts and availability.
            </p>
          </div>
          <a
            href="https://app.kingdommentor.com/signup"
            className="w-full sm:w-auto px-6 py-3 text-sm font-semibold text-white bg-primary hover:bg-primary-hover rounded-xl text-center transition-colors shadow-sm"
          >
            Enroll in App &rarr;
          </a>
        </div>
      </div>
    </div>
  );
}
