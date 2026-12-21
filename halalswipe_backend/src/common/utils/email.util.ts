import nodemailer, { Transporter } from 'nodemailer';
import { env } from '../../config/env.config';

let smtpTransport: Transporter | null = null;
function getSmtpTransport(): Transporter {
  if (!smtpTransport) {
    smtpTransport = nodemailer.createTransport({
      host: env.SMTP_HOST,
      port: Number(env.SMTP_PORT),
      secure: env.SMTP_SECURE === 'true',
      auth: env.SMTP_USER ? { user: env.SMTP_USER, pass: env.SMTP_PASS } : undefined,
      connectionTimeout: 10000,
      socketTimeout: 15000,
    });
  }
  return smtpTransport;
}

export interface SendEmailOptions {
  to: string;
  subject: string;
  html: string;
  text: string;
}

/**
 * Sends an email via SMTP if SMTP_HOST is configured, else via Resend if
 * RESEND_API_KEY is configured; otherwise logs the email payload in non-production environments.
 */
export async function sendEmail(options: SendEmailOptions): Promise<{ delivered: boolean }> {
  if (env.SMTP_HOST) {
    try {
      await getSmtpTransport().sendMail({
        from: env.EMAIL_FROM,
        to: options.to,
        subject: options.subject,
        html: options.html,
        text: options.text,
      });
      return { delivered: true };
    } catch (err) {
      console.error(`❌ SMTP failed to send email to ${options.to}: ${(err as Error).message}`);
      return { delivered: false };
    }
  }

  if (env.RESEND_API_KEY) {
    const response = await fetch('https://api.resend.com/emails', {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${env.RESEND_API_KEY}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        from: env.EMAIL_FROM,
        to: [options.to],
        subject: options.subject,
        html: options.html,
        text: options.text,
      }),
    });

    if (!response.ok) {
      const errorBody = await response.text().catch(() => '');
      console.error(`❌ Failed to send email to ${options.to}: ${response.status} ${errorBody}`);
      return { delivered: false };
    }

    return { delivered: true };
  }

  console.info(
    `📧 [Email Fallback - No RESEND_API_KEY configured]\nTo: ${options.to}\nSubject: ${options.subject}\n${options.text}`,
  );
  return { delivered: false };
}

export function maskEmail(email: string): string {
  const [local, domain] = email.split('@');
  if (!local || !domain) return '***';
  const visible = local.slice(0, Math.min(2, local.length));
  return `${visible}${'*'.repeat(Math.max(2, local.length - visible.length))}@${domain}`;
}
