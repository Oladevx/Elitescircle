import Link from "next/link";

export default function Home() {
  return (
    <main className="flex-1">
      <section className="max-w-6xl mx-auto px-4 py-20 text-center">
        <span className="inline-block px-4 py-1.5 text-xs font-semibold text-primary bg-primary/10 rounded-full mb-6">
          Verified Christian Mentorship Platform
        </span>
        <h1 className="text-5xl font-extrabold tracking-tight text-foreground max-w-3xl mx-auto mb-5">
          Grow in Faith Through Structured Discipleship & Mentorship
        </h1>
        <p className="text-lg text-gray-600 dark:text-gray-400 max-w-2xl mx-auto mb-8">
          ElitesCircle connects you with verified Christian mentors for 1-on-1
          guidance, cohort-based programs, and accountable spiritual growth.
        </p>
        <div className="flex flex-col sm:flex-row gap-4 justify-center">
          <Link
            href="https://elitescircle.web.app/signup"
            className="px-8 py-3.5 text-sm font-semibold text-white bg-primary hover:bg-primary-hover rounded-xl transition-colors shadow-sm"
          >
            Get Started
          </Link>
          <Link
            href="/mentors"
            className="px-8 py-3.5 text-sm font-semibold text-primary border border-primary/30 rounded-xl hover:bg-primary/5 transition-colors"
          >
            Browse Mentors
          </Link>
        </div>
      </section>

      <section className="max-w-6xl mx-auto px-4 pb-20">
        <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
          {[
            {
              title: "Verified Mentors",
              body: "Every mentor passes a multi-stage verification of credentials, ministry experience, and character reference.",
            },
            {
              title: "Cohort Accountability",
              body: "Learn alongside a small group of peers with structured lessons, live sessions, and shared goals.",
            },
            {
              title: "Faithful Foundations",
              body: "Biblical discipleship at the center — every program is built on Scripture and pastoral integrity.",
            },
          ].map((item) => (
            <div
              key={item.title}
              className="p-6 rounded-2xl border border-divider bg-surface shadow-sm"
            >
              <h2 className="text-xl font-semibold text-foreground mb-2">
                {item.title}
              </h2>
              <p className="text-sm text-gray-600 dark:text-gray-400 leading-relaxed">
                {item.body}
              </p>
            </div>
          ))}
        </div>
      </section>
    </main>
  );
}
