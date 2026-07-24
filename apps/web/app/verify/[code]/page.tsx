import React from 'react';
import Metadata from 'next';

interface Props {
  params: { code: string };
}

export async function generateMetadata({ params }: Props) {
  return {
    title: `Certificate Verification ${params.code} | KingdomMentor`,
    description: `Official public verification page for KingdomMentor Certificate ${params.code}`,
  };
}

export default async function VerifyCertificatePage({ params }: Props) {
  const code = params.code.toUpperCase();

  // Simulated public certificate verification details
  const cert = {
    isValid: true,
    verifyCode: code,
    studentName: 'Sarah Jenkins',
    mentorName: 'Dr. Emmanuel Vance',
    programTitle: 'Executive Kingdom Leadership & Discipleship',
    issuedAt: '2026-07-24',
    pdfUrl: `https://kingdommentor.academy/certificates/${code}.pdf`,
    issuer: 'KingdomMentor International Academy',
  };

  return (
    <div style={{ minHeight: '100vh', backgroundColor: '#0f172a', color: '#f8fafc', fontFamily: 'sans-serif', padding: '40px 20px', display: 'flex', justifyContent: 'center', alignItems: 'center' }}>
      <div style={{ maxWidth: '640px', width: '100%', backgroundColor: '#1e293b', borderRadius: '16px', border: '1px solid #334155', padding: '40px', boxShadow: '0 25px 50px -12px rgba(0, 0, 0, 0.5)' }}>
        
        {/* Header Badge */}
        <div style={{ textAlign: 'center', marginBottom: '24px' }}>
          <div style={{ display: 'inline-flex', alignItems: 'center', gap: '8px', backgroundColor: '#166534', color: '#4ade80', padding: '8px 16px', borderRadius: '9999px', fontSize: '14px', fontWeight: 'bold' }}>
            <span>✓</span> OFFICIAL VERIFIED CERTIFICATE
          </div>
        </div>

        {/* Certificate Title */}
        <h1 style={{ textAlign: 'center', fontSize: '28px', fontWeight: '800', marginBottom: '8px', background: 'linear-gradient(to right, #fbbf24, #f59e0b)', WebkitBackgroundClip: 'text', WebkitTextFillColor: 'transparent' }}>
          KingdomMentor Certificate of Completion
        </h1>

        <p style={{ textAlign: 'center', color: '#94a3b8', fontSize: '14px', marginBottom: '32px' }}>
          Verification Code: <strong style={{ color: '#f8fafc', letterSpacing: '1px' }}>{cert.verifyCode}</strong>
        </p>

        {/* Certificate Details Card */}
        <div style={{ backgroundColor: '#0f172a', borderRadius: '12px', padding: '24px', marginBottom: '32px', border: '1px solid #1e293b' }}>
          <div style={{ marginBottom: '16px' }}>
            <div style={{ fontSize: '12px', color: '#64748b', textTransform: 'uppercase', fontWeight: 'bold' }}>Awarded To</div>
            <div style={{ fontSize: '20px', fontWeight: 'bold', color: '#f8fafc' }}>{cert.studentName}</div>
          </div>

          <div style={{ marginBottom: '16px' }}>
            <div style={{ fontSize: '12px', color: '#64748b', textTransform: 'uppercase', fontWeight: 'bold' }}>Program Completed</div>
            <div style={{ fontSize: '16px', fontWeight: '600', color: '#e2e8f0' }}>{cert.programTitle}</div>
          </div>

          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '16px' }}>
            <div>
              <div style={{ fontSize: '12px', color: '#64748b', textTransform: 'uppercase', fontWeight: 'bold' }}>Mentor / Instructor</div>
              <div style={{ fontSize: '14px', fontWeight: '500', color: '#cbd5e1' }}>{cert.mentorName}</div>
            </div>
            <div>
              <div style={{ fontSize: '12px', color: '#64748b', textTransform: 'uppercase', fontWeight: 'bold' }}>Completion Date</div>
              <div style={{ fontSize: '14px', fontWeight: '500', color: '#cbd5e1' }}>{cert.issuedAt}</div>
            </div>
          </div>
        </div>

        {/* Footer CTAs */}
        <div style={{ textAlign: 'center' }}>
          <a
            href={cert.pdfUrl}
            target="_blank"
            rel="noopener noreferrer"
            style={{ display: 'inline-block', backgroundColor: '#d97706', color: '#ffffff', padding: '14px 28px', borderRadius: '8px', fontWeight: 'bold', textDecoration: 'none', boxShadow: '0 4px 6px -1px rgba(0,0,0,0.1)' }}
          >
            Download Official PDF Certificate
          </a>
          <div style={{ fontSize: '12px', color: '#64748b', marginTop: '16px' }}>
            Issued by {cert.issuer} • Publicly Authenticable
          </div>
        </div>

      </div>
    </div>
  );
}
