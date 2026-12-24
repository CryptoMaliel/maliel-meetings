# Maliel Meetings

A Next.js starter for a two-sided personal scheduling platform. This repository contains the product foundation, UI shell, UTC conversion helpers, Google Calendar/Meet event creation, email adapter, and Supabase schema.

## Important status

This is an implementation starter, not a deployed or fully production-verified service. The public UI currently uses illustrative December 2026 dates and placeholder availability. Do not accept real bookings until the remaining API routes, authenticated admin screens, cron worker, provider credentials, policies, and end-to-end tests are configured.

## Stack

- Next.js 15 / React 19 / TypeScript
- Supabase Postgres for bookings, recurring availability, overrides, notifications, and audit history
- Google Calendar API with conferenceData to create Google Meet links and send calendar invitations
- Resend adapter for transactional mail
- UTC instants stored as `timestamptz`; attendee IANA timezone stored separately

## Setup

1. Create a Supabase project and run `supabase/schema.sql` in its SQL editor.
2. Copy `.env.example` to `.env.local` and fill every required value.
3. Configure Google Cloud OAuth with Calendar API enabled. Grant calendar event creation permissions, complete OAuth consent, and store the refresh token server-side only.
4. Verify a sending domain with Resend and set `EMAIL_FROM`.
5. Add the remaining server routes and admin authentication before deployment. Keep `SUPABASE_SERVICE_ROLE_KEY`, Google secrets, and Resend key server-only.
6. Run `npm install`, then `npm run dev`.

## Production requirements before launch

- Implement `/api/bookings` with Zod validation, rate limiting, CAPTCHA/abuse controls, availability recomputation on the server, and an atomic database transaction. The exclusion constraint in the schema is the final defense against overlapping active appointments.
- Implement secure admin authentication restricted to `ADMIN_EMAIL`, plus role checks for every admin mutation.
- Implement admin CRUD for weekly rules, date overrides, profile, project URLs, bookings, rescheduling, and cancellations.
- Implement Google OAuth callback/token refresh and store tokens encrypted in a server secret store or protected database column.
- On booking, create the Google event, persist event ID/Meet URL, send attendee and host email, and compensate/cancel the event if persistence fails.
- Add a scheduled worker/cron endpoint secured by `CRON_SECRET` that sends reminders at 3 days, 1 day, 1 hour, 10 minutes, and start time. Use an idempotency key per booking/reminder type and record sent timestamps.
- Add email templates for booking, reschedule, cancellation, reminders, and failure alerts.
- Add tests for DST boundaries, timezone conversion, concurrent booking attempts, recurring rules, date overrides, and rescheduling.
- Configure backups, monitoring, error reporting, data retention, privacy notice, and terms.

## Product behavior

- The project cards use `#` placeholders until the owner supplies destination URLs. Store final URLs in the `profiles.project_links` JSON object and render only validated HTTPS URLs.
- Unavailable dates and booked time slots should remain visible, use pale red with a diagonal strike-through, and be disabled.
- Calendar month navigation must be dynamic; the sample UI is only a visual shell.
- Store all appointment instants as UTC ISO timestamps. Store the visitor's IANA timezone (for example `Africa/Lagos`) and render both local and UTC times in confirmations.
