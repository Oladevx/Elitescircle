import { Metadata } from 'next';
import Link from 'next/link';

interface Props {
  params: Promise<{ slug: string }>;
}

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const { slug } = await params;
  const title = slug.replace(/-/g, ' ').replace(/\b\w/g, (c) => c.toUpperCase());

  return {
    title: `${title} | Mentorship Program`,
    description: `Enroll in ${title} on KingdomMentor — structured discipleship, live sessions, and practical Christian growth.`,
    openGraph: {
      title: `${title} — Kingdom Mentorship Program`,
      description: `Structured discipleship program hosted by verified Christian mentors.`,
    },
  };
}

export default async function ProgramPage({ params }: Props) {
  const { slug } = await params;
  const title = slug.replace(/-/g, ' ').replace(/\b\w/g, (c) => c.toUpperCase());

  // Schema.org Course JSON-LD
  const jsonLd = {
    '@context': 'https://schema.org',
    '@type': 'Course',
    name: title,
    description: `Structured Christian mentorship program on KingdomMentor platform.`,
    provider: {
      '@type': 'Organization',
      name: 'KingdomMentor',
      sameAs: 'https://kingdommentor.com',
    },
  };

  return (
    <div className="max-w-4xl mx-auto px-4 py-12">
      <script
        type="application/ld+json"
        dangerouslySetInnerHTML={{ __html: JSON.stringify(jsonLd) }}
      />

      <div className="p-8 rounded-3xl border border-divider bg-surface shadow-sm mb-8">
        <span className="inline-block px-3 py-1 text-xs font-semibold text-primary bg-primary/10 rounded-full mb-4">
          Published Program
        </span>
        <h1 className="text-4xl font-bold text-foreground mb-3">{title}</h1>
        <p className="text-lg text-gray-600 mb-8 leading-relaxed">
          A comprehensive 12-week mentorship cohort focused on spiritual formation, biblical leadership, and community accountability.
        </p>

        <div className="bg-surface-variant p-6 rounded-2xl mb-8 grid grid-cols-2 sm:grid-cols-3 gap-4">
          <div>
            <p className="text-xs text-gray-500 font-medium">Format</p>
            <p className="text-sm font-semibold text-foreground">Cohort (Live + Modules)</p>
          </div>
          <div>
            <p className="text-xs text-gray-500 font-medium">Duration</p>
            <p className="text-sm font-semibold text-foreground">12 Weeks</p>
          </div>
          <div>
            <p className="text-xs text-gray-500 font-medium">Certificate</p>
            <p className="text-sm font-semibold text-foreground">Verifiable PDF</p>
          </div>
        </div>

        <div className="border-t border-divider pt-6 flex flex-col sm:flex-row items-center justify-between gap-4">
          <div>
            <p className="text-base font-bold text-primary">$150 USD</p>
            <p className="text-xs text-gray-500">Secure payment via Paystack / Stripe</p>
          </div>
          <a
            href="https://app.kingdommentor.com/student/my-programs"
            className="w-full sm:w-auto px-6 py-3 text-sm font-semibold text-white bg-primary hover:bg-primary-hover rounded-xl text-center transition-colors shadow-sm"
          >
            Apply & Enroll in App &rarr;
          </a>
        </div>
      </div>
    </div>
  );
}
