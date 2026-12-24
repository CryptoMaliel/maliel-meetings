import { google } from 'googleapis';

export function calendarClient() {
  const auth = new google.auth.OAuth2(process.env.GOOGLE_CLIENT_ID, process.env.GOOGLE_CLIENT_SECRET, process.env.GOOGLE_REDIRECT_URI);
  auth.setCredentials({ refresh_token: process.env.GOOGLE_REFRESH_TOKEN });
  return google.calendar({ version: 'v3', auth });
}

export async function createMeetEvent(input: { name: string; email: string; reason: string; startUtc: string; endUtc: string }) {
  const calendar = calendarClient();
  const response = await calendar.events.insert({
    calendarId: process.env.GOOGLE_CALENDAR_ID || 'primary',
    conferenceDataVersion: 1,
    sendUpdates: 'all',
    requestBody: {
      summary: `${input.name} x Maliel`,
      description: `Meeting reason: ${input.reason}`,
      start: { dateTime: input.startUtc, timeZone: 'UTC' },
      end: { dateTime: input.endUtc, timeZone: 'UTC' },
      attendees: [{ email: input.email }, { email: process.env.ADMIN_EMAIL || 'maliel@miimal.com' }],
      conferenceData: { createRequest: { requestId: crypto.randomUUID(), conferenceSolutionKey: { type: 'hangoutsMeet' } } },
    },
  });
  return { eventId: response.data.id!, meetUrl: response.data.hangoutLink! };
}
