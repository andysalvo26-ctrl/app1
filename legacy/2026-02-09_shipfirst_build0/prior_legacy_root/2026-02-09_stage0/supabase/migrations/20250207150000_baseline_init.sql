-- Baseline MVP schema

create extension if not exists "pgcrypto";

create table if not exists users (
  session_id uuid primary key,
  created_at timestamptz not null default now()
);

create table if not exists preferences (
  session_id uuid primary key references users(session_id) on delete cascade,
  time_of_day text not null default 'Any',
  activity_constraint text not null default 'low effort',
  reminders boolean not null default false,
  updated_at timestamptz not null default now()
);

create table if not exists guidance_templates (
  id text primary key,
  category text not null,
  text text not null,
  low_effort boolean not null default false,
  requires_social boolean not null default false,
  movement boolean not null default false,
  active boolean not null default true
);

create table if not exists guidance_snapshots (
  id uuid primary key default gen_random_uuid(),
  version text unique not null,
  created_at timestamptz not null default now(),
  weights jsonb not null default '{}'::jsonb,
  disabled_templates text[] not null default '{}',
  notes text
);

create table if not exists checkins (
  id uuid primary key default gen_random_uuid(),
  session_id uuid not null references users(session_id) on delete cascade,
  created_at timestamptz not null default now(),
  energy_level text not null,
  mood_stability text not null,
  pressure_level text not null,
  focus_clarity text not null,
  social_connection text not null,
  sleep_quality text not null,
  user_note text,
  state_tags text[] not null default '{}',
  state_summary text[] not null default '{}',
  snapshot_version text
);

create table if not exists research_runs (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  status text not null,
  summary text,
  sources jsonb
);

create table if not exists audit_logs (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  event text not null,
  details jsonb
);

-- RLS
alter table users enable row level security;
alter table preferences enable row level security;
alter table guidance_templates enable row level security;
alter table guidance_snapshots enable row level security;
alter table checkins enable row level security;
alter table research_runs enable row level security;
alter table audit_logs enable row level security;

-- Explicitly deny direct access from anon/authenticated roles
create policy "deny_all_users" on users for all to public using (false) with check (false);
create policy "deny_all_preferences" on preferences for all to public using (false) with check (false);
create policy "deny_all_templates" on guidance_templates for all to public using (false) with check (false);
create policy "deny_all_snapshots" on guidance_snapshots for all to public using (false) with check (false);
create policy "deny_all_checkins" on checkins for all to public using (false) with check (false);
create policy "deny_all_research" on research_runs for all to public using (false) with check (false);
create policy "deny_all_audit" on audit_logs for all to public using (false) with check (false);

-- Seed templates
insert into guidance_templates (id, category, text, low_effort, requires_social, movement, active) values
  ('AR1', 'Arousal Regulation', 'Take 60 seconds for a slow breath cycle: inhale 4, exhale 6.', true, false, false, true),
  ('AR2', 'Arousal Regulation', 'Do a 2-minute body scan to reduce tension.', true, false, false, true),
  ('FR1', 'Friction Reduction', 'Shrink the next task to the first 2 minutes.', true, false, false, true),
  ('FR2', 'Friction Reduction', 'Clear one small surface to reduce visual noise.', false, false, false, true),
  ('MA1', 'Micro-Action Planning', 'Pick one thing that would make today feel 10% better. Do the first step.', false, false, false, true),
  ('MA2', 'Micro-Action Planning', 'Set a 10-minute timer and start, then stop when it ends.', false, false, false, true),
  ('CN1', 'Connection Nudge', 'Send a short check-in message to someone you trust.', false, true, false, true),
  ('CN2', 'Connection Nudge', 'Take a 5-minute walk where you can see other people.', false, false, true, true),
  ('RS1', 'Recovery Support', 'If energy is low, take a short break without screens.', true, false, false, true),
  ('RS2', 'Recovery Support', 'If sleep was poor, keep plans light and choose one priority.', false, false, false, true)
on conflict (id) do nothing;

-- Seed snapshot
insert into guidance_snapshots (version, weights, disabled_templates, notes)
values (
  'v1',
  '{"AR1":1,"AR2":1,"FR1":1,"FR2":1,"MA1":1,"MA2":1,"CN1":1,"CN2":1,"RS1":1,"RS2":1}'::jsonb,
  '{}',
  'Initial baseline snapshot'
)
on conflict (version) do nothing;
