import type { Metadata } from "next";
import { Geist, Geist_Mono } from "next/font/google";
import "./globals.css";

const geistSans = Geist({
  variable: "--font-geist-sans",
  subsets: ["latin"],
});

const geistMono = Geist_Mono({
  variable: "--font-geist-mono",
  subsets: ["latin"],
});

export const metadata: Metadata = {
  title: {
    default: "ElitesCircle — Christian Discipleship & Mentorship",
    template: "%s | ElitesCircle",
  },
  description:
    "ElitesCircle connects verified Christian mentors with discipleship cohorts, 1-on-1 mentorship, live teaching sessions, and structured growth programs.",
  openGraph: {
    title: "ElitesCircle — Christian Discipleship & Mentorship",
    description:
      "Verified Christian mentors, structured discipleship programs, live sessions, and peer accountability.",
    type: "website",
  },
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html
      lang="en"
      className={`${geistSans.variable} ${geistMono.variable} h-full antialiased`}
    >
      <body className="min-h-full flex flex-col">{children}</body>
    </html>
  );
}
