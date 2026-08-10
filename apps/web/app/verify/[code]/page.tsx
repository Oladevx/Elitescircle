import type { Metadata } from 'next';

interface Props {
  params: { code: string };
}

const API_BASE_URL =
  process.env.NEXT_PUBLIC_API_URL ?? 'https://elitescircle-api.onrender.com/api/v1';

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  return {
    title: `Certificate Verification ${params.code} | ElitesCircle`,
    description: `Official public verification page for ElitesCircle Certificate ${params.code}`,
  };
}

interface CertData {
  isValid: boolean;
  verifyCode: string;
  studentName: string;
  mentorName: string;
  programTitle: string;
  issuedAt: string;
  pdfUrl: string;
  issuer: string;
}

type VerificationResult =
  | { status: 'verified'; cert: CertData }
  | { status: 'invalid'; message: string }
  | { status: 'unavailable' };

async function verifyCertificate(code: string): Promise<VerificationResult> {
  try {
    const response = await fetch(
      `${API_BASE_URL}/certificates/verify/${encodeURIComponent(code)}`,
      { next: { revalidate: 0 } },
    );

    if (response.ok) {
      const data = await response.json();
      if (data && data.isValid) {
        return { status: 'verified', cert: data };
      }
      return { status: 'invalid', message: 'This certificate could not be verified.' };
    }

    if (response.status === 404) {
      let message = 'This certificate code does not match any issued certificate.';
      try {
        const body = await response.json();
        if (body?.message) message = body.message;
      } catch {
        // fall back to default message
      }
      return { status: 'invalid', message };
    }

    return { status: 'unavailable' };
  } catch {
    // API not configured or unreachable — never pretend a certificate is valid.
    return { status: 'unavailable' };
  }
}

function VerifiedCard({ cert }: { cert: CertData }) {
  return (
    <div style={{ maxWidth: '640px', width: '100%', backgroundColor: '#1e293b', borderRadius: '16px', border: '1px solid #334155', padding: '40px', boxShadow: '0 25px 50px -12px rgba(0, 0, 0, 0.5)' }}>

      {/* Header Badge */}
      <div style={{ textAlign: 'center', marginBottom: '24px' }}>
        <div style={{ display: 'inline-flex', alignItems: 'center', gap: '8px', backgroundColor: '#166534', color: '#4ade80', padding: '8px 16px', borderRadius: '9999px', fontSize: '14px', fontWeight: 'bold' }}>
          <span>✓</span> OFFICIAL VERIFIED CERTIFICATE
        </div>
      </div>

      {/* Certificate Title */}
      <h1 style={{ textAlign: 'center', fontSize: '28px', fontWeight: '800', marginBottom: '8px', background: 'linear-gradient(to right, #fbbf24, #f59e0b)', WebkitBackgroundClip: 'text', WebkitTextFillColor: 'transparent' }}>
        ElitesCircle Certificate of Completion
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
            <div style={{ fontSize: '14px', fontWeight: '500', color: '#cbd5e1' }}>
              {new Date(cert.issuedAt).toLocaleDateString('en-US', { year: 'numeric', month: 'long', day: 'numeric' })}
            </div>
          </div>
        </div>
      </div>

      {/* Footer CTAs */}
      <div style={{ textAlign: 'center' }}>
        {cert.pdfUrl ? (
          <a
            href={cert.pdfUrl}
            target="_blank"
            rel="noopener noreferrer"
            style={{ display: 'inline-block', backgroundColor: '#d97706', color: '#ffffff', padding: '14px 28px', borderRadius: '8px', fontWeight: 'bold', textDecoration: 'none', boxShadow: '0 4px 6px -1px rgba(0,0,0,0.1)' }}
          >
            Download Official PDF Certificate
          </a>
        ) : null}
        <div style={{ fontSize: '12px', color: '#64748b', marginTop: '16px' }}>
          Issued by {cert.issuer} • Publicly Authenticable
        </div>
      </div>

    </div>
  );
}

function RejectedCard({ title, message }: { title: string; message: string }) {
  return (
    <div style={{ maxWidth: '640px', width: '100%', backgroundColor: '#1e293b', borderRadius: '16px', border: '1px solid #334155', padding: '40px', boxShadow: '0 25px 50px -12px rgba(0, 0, 0, 0.5)', textAlign: 'center' }}>
      <div style={{ display: 'inline-flex', alignItems: 'center', gap: '8px', backgroundColor: '#7f1d1d', color: '#fca5a5', padding: '8px 16px', borderRadius: '9999px', fontSize: '14px', fontWeight: 'bold', marginBottom: '24px' }}>
        <span>✕</span> VERIFICATION UNSUCCESSFUL
      </div>
      <h1 style={{ textAlign: 'center', fontSize: '24px', fontWeight: '800', marginBottom: '8px', color: '#f8fafc' }}>{title}</h1>
      <p style={{ textAlign: 'center', color: '#94a3b8', fontSize: '14px', marginBottom: '8px' }}>{message}</p>
      <p style={{ textAlign: 'center', color: '#64748b', fontSize: '13px', marginBottom: '24px' }}>
        If you believe this is an error, please contact ElitesCircle support with your certificate code.
      </p>
    </div>
  );
}

export default async function VerifyCertificatePage({ params }: Props) {
  const code = params.code.toUpperCase();
  const result = await verifyCertificate(code);

  return (
    <div style={{ minHeight: '100vh', backgroundColor: '#0f172a', color: '#f8fafc', fontFamily: 'sans-serif', padding: '40px 20px', display: 'flex', justifyContent: 'center', alignItems: 'center' }}>
      {result.status === 'verified' ? (
        <VerifiedCard cert={result.cert} />
      ) : result.status === 'invalid' ? (
        <RejectedCard
          title={`No certificate found for "${code}"`}
          message={result.message}
        />
      ) : (
        <RejectedCard
          title="Verification service unavailable"
          message="We could not reach the certificate verification service right now. Please try again later."
        />
      )}
    </div>
  );
}
