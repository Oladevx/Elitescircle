import { notFound } from 'next/navigation';

interface Props {
  params: Promise<{ slug: string }>;
}

// Mentor profiles are not hosted on this site — the live, verified directory
// lives in the ElitesCircle platform. Any mentor slug here is unknown.
export default async function MentorProfilePage({ params }: Props) {
  await params;
  notFound();
}
