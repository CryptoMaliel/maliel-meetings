import { Resend } from 'resend';
const resend = new Resend(process.env.RESEND_API_KEY);
export async function sendBookingEmail(input: { to: string; subject: string; html: string }) {
  if (!process.env.RESEND_API_KEY || !process.env.EMAIL_FROM) throw new Error('Email provider is not configured');
  return resend.emails.send({ from: process.env.EMAIL_FROM, to: input.to, subject: input.subject, html: input.html });
}
