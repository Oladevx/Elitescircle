import { Metadata } from 'next';
import Link from 'next/link';

export const metadata: Metadata = {
  title: 'Verified Christian Mentors | KingdomMentor',
  description:
    'Browse experienced, verified Christian pastors, leaders, and mentors for 1-on-1 guidance, cohorts, and discipleship.',
  openGraph: {
    title: 'Verified Christian Mentors | KingdomMentor',
    description:
      'Browse experienced, verified Christian pastors, leaders, and mentors for 1-on-1 guidance, cohorts, and discipleship.',
  },
};

interface MentorItem {
  id: string;
  name: string;
  ministry: string;
  bio: string;
  slug: string;
  category: string;
}

// Sample server-rendered verified mentor data (in production queries Supabase directly)
const verifiedMentors: MentorItem[] = [
  {
    id: 'm1',
    name: 'Pastor David Okon',
    ministry: 'Grace Discipleship Ministries',
    bio: 'Equipping believers in pastoral leadership, ministry growth, and biblical counseling for over 12 years.',
    slug: 'pastor-david-okon',
    category: 'Pastor / Ministry Leader',
  },
  {
    id: 'm2',
    name: 'Dr. Elizabeth Mensah',
    ministry: 'Kingdom Leadership Academy',
    bio: 'Author & executive leadership coach specializing in marketplace ministry and organizational ethics.',
    slug: 'dr-elizabeth-mensah',
    category: 'Marketplace Coach',
  },
];

export default function MentorsDirectoryPage() {
  return (
    <div className="max-w-6xl mx-auto px-4 py-12">
      <div className="text-center mb-12">
        <h1 className="text-4xl font-bold tracking-tight text-primary mb-3">
          Verified Christian Mentors
        </h1>
        <p className="text-lg text-gray-600 max-w-2xl mx-auto">
          Connect with vetted pastors, scholars, and marketplace leaders dedicated to biblical discipleship and spiritual growth.
        </p>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 gap-8">
        {verifiedMentors.map((mentor) => (
          <div
            key={mentor.id}
            className="p-6 rounded-2xl border border-divider bg-surface shadow-sm hover:shadow-md transition-shadow"
          >
            <div className="inline-block px-3 py-1 text-xs font-semibold text-primary bg-primary/10 rounded-full mb-3">
              {mentor.category}
            </div>
            <h2 className="text-2xl font-semibold mb-1 text-foreground">
              {mentor.name}
            </h2>
            <p className="text-sm font-medium text-secondary mb-3">
              {mentor.ministry}
            </p>
            <p className="text-sm text-gray-600 mb-6 line-clamp-3">
              {mentor.bio}
            </p>
            <div className="flex items-center justify-between">
              <Link
                href={`/mentors/${mentor.slug}`}
                className="text-sm font-semibold text-primary hover:underline"
              >
                View Profile &rarr;
              </Link>
              <a
                href={`https://app.kingdommentor.com/student/mentors`}
                className="px-4 py-2 text-sm font-semibold text-white bg-primary hover:bg-primary-hover rounded-xl transition-colors"
              >
                Connect in App
              </a>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}
