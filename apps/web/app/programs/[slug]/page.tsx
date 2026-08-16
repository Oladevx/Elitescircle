import { notFound } from 'next/navigation';

interface Props {
  params: Promise<{ slug: string }>;
}

// Program details (pricing, schedule, curriculum) are maintained by mentors in
// the ElitesCircle platform — nothing is fabricated for arbitrary slugs here.
export default async function ProgramPage({ params }: Props) {
  await params;
  notFound();
}
