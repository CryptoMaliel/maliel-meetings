create extension if not exists pgcrypto;
create type booking_status as enum ('confirmed','rescheduled','cancelled','completed');
create table if not exists profiles (
  id uuid primary key default gen_random_uuid(),
  display_name text not null default 'Maliel',
  admin_email text not null default 'maliel@miimal.com',
  photo_url text,
  show_photo boolean not null default false,
  bio text,
  services jsonb not null default '["Business Partnership","MiiMal","Yutooba","Investment","Marketing Strategy","Collaboration","General Discussion","Other"]'::jsonb,
  project_links jsonb not null default '{"Yutooba":"#","MiiMal":"#","Apexium":"#"}'::jsonb,
  updated_at timestamptz not null default now()
);
create table if not exists availability_rules (
  id uuid primary key default gen_random_uuid(),
  weekday smallint check (weekday between 0 and 6),
  start_minute smallint not null check (start_minute between 0 and 1439),
  end_minute smallint not null check (end_minute between 1 and 1440),
  timezone text not null default 'Africa/Lagos',
  active boolean not null default true,
  check (end_minute > start_minute)
);
create table if not exists availability_overrides (
  id uuid primary key default gen_random_uuid(),
  local_date date not null unique,
  unavailable boolean not null default true,
  start_minute smallint,
  end_minute smallint,
  note text
);
create table if not exists bookings (
  id uuid primary key default gen_random_uuid(),
  attendee_name text not null,
  attendee_email text not null,
  reason text not null,
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  attendee_timezone text not null,
  status booking_status not null default 'confirmed',
  google_event_id text,
  meet_url text,
  reschedule_reason text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (ends_at > starts_at)
);
create index if not exists bookings_starts_at_idx on bookings(starts_at);
create index if not exists bookings_status_idx on bookings(status);
create table if not exists notifications (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid references bookings(id) on delete cascade,
  kind text not null,
  title text not null,
  body text not null,
  scheduled_for timestamptz,
  sent_at timestamptz,
  created_at timestamptz not null default now()
);
create table if not exists audit_log (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid references bookings(id) on delete set null,
  actor text not null,
  action text not null,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);
-- Prevent overlapping active appointments, including simultaneous booking attempts.
create extension if not exists btree_gist;
alter table bookings drop constraint if exists no_overlapping_active_bookings;
alter table bookings add constraint no_overlapping_active_bookings
  exclude using gist (tstzrange(starts_at, ends_at, '[)') with &&)
  where (status in ('confirmed','rescheduled'));
-- Enable RLS. Public users can only create/read no booking rows directly; use validated server routes.
alter table profiles enable row level security;
alter table availability_rules enable row level security;
alter table availability_overrides enable row level security;
alter table bookings enable row level security;
alter table notifications enable row level security;
alter table audit_log enable row level security;
create policy "public can read public profile" on profiles for select using (true);
create policy "public can read availability rules" on availability_rules for select using (active = true);
create policy "public can read date overrides" on availability_overrides for select using (true);
-- All writes and booking PII are server-only via the service role. Never expose service role key to browser.
