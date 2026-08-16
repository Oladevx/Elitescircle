import { Metadata } from 'next';
import Link from 'next/link';

export const metadata: Metadata = {
  title: 'Verified Christian Mentors | ElitesCircle',
  description:
    'Browse experienced, verified Christian pastors, leaders, and mentors for 1-on-1 guidance, cohorts, and discipleship.',
  openGraph: {
    title: 'Verified Christian Mentors | ElitesCircle',
    description:
      'Browse experienced, verified Christian pastors, leaders, and mentors for 1-on-1 guidance, cohorts, and discipleship.',
  },
};

export default function MentorsDirectoryPage() {
  return (
    <div className="max-w-6xl mx-auto px-4 py-12">
      <div className="text-center mb-12">
        <h1 className="text-4xl font-bold tracking-tight text-primary mb-3">
          Verified Christian Mentors
        </h1>
        <p className="text-lg text-gray-600 max-w-2xl mx-auto">
          Connect with vetted pastors, scholars, and marketplace leaders
          dedicated to biblical discipleship and spiritual growth.
        </p>
      </div>

      <div className="p-8 rounded-2xl border border-divider bg-surface text-center">
        <p className="text-lg font-semibold text-foreground mb-2">
          The live mentor directory is inside the platform
        </p>
        <p className="text-sm text-gray-600 mb-6 max-w-xl mx-auto">
          Verified mentors and their published programs are listed in the
          ElitesCircle app, where every profile is pulled straight from our
          verification pipeline — no listings are seeded or invented here.
        </p>
        <Link
          href="https://elitescircle.web.app/#/landing/mentors"
          className="inline-block px-5 py-2.5 text-sm font-semibold text-white bg-primary hover:bg-primary-hover rounded-xl transition-colors"
        >
          Browse Mentors on ElitesCircle
        </Link>
      </div>
    </div>
  );
}
