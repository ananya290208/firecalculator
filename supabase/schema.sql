-- =============================================================================
-- aananya.in — Unified Supabase Schema & Row-Level Security (RLS)
-- Covers:
--   1. Unified User Profiles & Directory (shared across FIRE & Good Habits)
--   2. Private FIRE & Desi Retirement Scenarios (strictly private per user)
--   3. Private Personal Habits & Daily Check-Ins (synced across all devices)
--   4. Multi-User Accountability Teams, Feed Check-Ins & Group Challenges
--
-- How to apply:
--   Open Supabase Dashboard -> SQL Editor -> New Query -> Paste & Run.
--   Safe to re-run (idempotent).
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. PROFILES (Unified User Identity & Challenge Directory)
-- -----------------------------------------------------------------------------
create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  name text not null,
  email text not null unique,
  bio text not null default 'Living with intention and building daily consistency.',
  my_why text not null default 'Showing up every day compounds into remarkable achievements.',
  avatar_initials text not null default 'U',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

drop policy if exists "Authenticated users can view profiles directory" on public.profiles;
create policy "Authenticated users can view profiles directory"
  on public.profiles
  for select
  to authenticated
  using (true);

drop policy if exists "Users can insert their own profile" on public.profiles;
create policy "Users can insert their own profile"
  on public.profiles
  for insert
  to authenticated
  with check (auth.uid() = id);

drop policy if exists "Users can update their own profile" on public.profiles;
create policy "Users can update their own profile"
  on public.profiles
  for update
  to authenticated
  using (auth.uid() = id)
  with check (auth.uid() = id);

-- Trigger: auto-create profile row when a new user signs up via Supabase Auth
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_name text;
  v_initials text;
begin
  v_name := coalesce(
    nullif(trim(new.raw_user_meta_data ->> 'name'), ''),
    split_part(coalesce(new.email, 'User'), '@', 1)
  );
  v_initials := upper(left(v_name, 2));

  insert into public.profiles (id, name, email, bio, my_why, avatar_initials)
  values (
    new.id,
    v_name,
    lower(coalesce(new.email, '')),
    coalesce(nullif(trim(new.raw_user_meta_data ->> 'bio'), ''), 'Living with intention and building daily consistency.'),
    coalesce(nullif(trim(new.raw_user_meta_data ->> 'my_why'), ''), 'Showing up every day compounds into remarkable achievements.'),
    v_initials
  )
  on conflict (id) do update set
    name = excluded.name,
    email = excluded.email,
    updated_at = now();

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- -----------------------------------------------------------------------------
-- 2. PRIVATE FIRE & DESI RETIREMENT PROFILE (Strictly Private per User)
-- -----------------------------------------------------------------------------
create table if not exists public.fire_profiles (
  user_id uuid primary key references auth.users (id) on delete cascade,
  scenario_json jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.fire_profiles enable row level security;

drop policy if exists "Users can only read own FIRE profile" on public.fire_profiles;
create policy "Users can only read own FIRE profile"
  on public.fire_profiles
  for select
  to authenticated
  using (auth.uid() = user_id);

drop policy if exists "Users can only insert own FIRE profile" on public.fire_profiles;
create policy "Users can only insert own FIRE profile"
  on public.fire_profiles
  for insert
  to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "Users can only update own FIRE profile" on public.fire_profiles;
create policy "Users can only update own FIRE profile"
  on public.fire_profiles
  for update
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Users can only delete own FIRE profile" on public.fire_profiles;
create policy "Users can only delete own FIRE profile"
  on public.fire_profiles
  for delete
  to authenticated
  using (auth.uid() = user_id);

-- -----------------------------------------------------------------------------
-- 3. PERSONAL HABITS & DAILY CHECK-INS (Private & Multi-Device Synced)
-- -----------------------------------------------------------------------------
create table if not exists public.habits (
  id text primary key,
  user_id uuid not null references auth.users (id) on delete cascade,
  title text not null,
  category text not null default 'custom',
  stacking_routine text not null default '',
  target_frequency text not null default 'Daily',
  target_duration_minutes int not null default 20,
  target_metric_value double precision,
  target_metric_unit text,
  is_archived boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_habits_user_id on public.habits (user_id);

alter table public.habits enable row level security;

drop policy if exists "Users manage own habits" on public.habits;
create policy "Users manage own habits"
  on public.habits
  for all
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create table if not exists public.habit_check_ins (
  id text primary key,
  habit_id text not null references public.habits (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  date_string text not null,
  completed boolean not null default true,
  metric_value double precision,
  metric_unit text,
  notes text,
  completed_at timestamptz not null default now()
);

create unique index if not exists idx_habit_check_ins_unique
  on public.habit_check_ins (habit_id, user_id, date_string);

alter table public.habit_check_ins enable row level security;

drop policy if exists "Users manage own check-ins" on public.habit_check_ins;
create policy "Users manage own check-ins"
  on public.habit_check_ins
  for all
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- -----------------------------------------------------------------------------
-- 4. MULTI-USER TEAMS, TEAM CHECK-INS & GROUP CHALLENGES
-- -----------------------------------------------------------------------------
create table if not exists public.teams (
  id text primary key,
  name text not null,
  description text not null default '',
  focus_area text not null default 'General',
  invite_code text not null unique,
  created_by uuid not null references auth.users (id) on delete cascade,
  member_ids text[] not null default '{}',
  created_at timestamptz not null default now()
);

alter table public.teams enable row level security;

-- Authenticated users can discover/join teams via invite code or view teams they belong to
drop policy if exists "Authenticated users can view teams" on public.teams;
create policy "Authenticated users can view teams"
  on public.teams
  for select
  to authenticated
  using (true);

drop policy if exists "Authenticated users can create teams" on public.teams;
create policy "Authenticated users can create teams"
  on public.teams
  for insert
  to authenticated
  with check (auth.uid() = created_by);

drop policy if exists "Members or joiners can update team membership" on public.teams;
create policy "Members or joiners can update team membership"
  on public.teams
  for update
  to authenticated
  using (true)
  with check (true);

create table if not exists public.team_check_ins (
  id text primary key,
  team_id text not null references public.teams (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  user_name text not null,
  habit_title text not null default 'Habit',
  category text not null default 'custom',
  note text not null default '',
  high_fives text[] not null default '{}',
  timestamp timestamptz not null default now()
);

create index if not exists idx_team_check_ins_team_id on public.team_check_ins (team_id);

alter table public.team_check_ins enable row level security;

drop policy if exists "Authenticated users can read team check-ins" on public.team_check_ins;
create policy "Authenticated users can read team check-ins"
  on public.team_check_ins
  for select
  to authenticated
  using (true);

drop policy if exists "Users can post own team check-ins" on public.team_check_ins;
create policy "Users can post own team check-ins"
  on public.team_check_ins
  for insert
  to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "Authenticated users can react with high-fives" on public.team_check_ins;
create policy "Authenticated users can react with high-fives"
  on public.team_check_ins
  for update
  to authenticated
  using (true)
  with check (true);

create table if not exists public.challenges (
  id text primary key,
  title text not null,
  description text not null default '',
  category text not null default 'custom',
  target_metric double precision not null,
  metric_unit text not null default 'days',
  start_date timestamptz not null default now(),
  end_date timestamptz not null,
  created_by uuid not null references auth.users (id) on delete cascade,
  participant_ids text[] not null default '{}',
  participant_progress jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

alter table public.challenges enable row level security;

drop policy if exists "Authenticated users can view challenges" on public.challenges;
create policy "Authenticated users can view challenges"
  on public.challenges
  for select
  to authenticated
  using (true);

drop policy if exists "Authenticated users can create challenges" on public.challenges;
create policy "Authenticated users can create challenges"
  on public.challenges
  for insert
  to authenticated
  with check (auth.uid() = created_by);

drop policy if exists "Authenticated users can join or log challenge progress" on public.challenges;
create policy "Authenticated users can join or log challenge progress"
  on public.challenges
  for update
  to authenticated
  using (true)
  with check (true);


-- -----------------------------------------------------------------------------
-- 5. GLOBAL SITE VISIT COUNTER (Accessible to Anonymous & Authenticated Visitors)
-- -----------------------------------------------------------------------------
create table if not exists public.site_metrics (
  key text primary key,
  visit_count bigint not null default 0,
  updated_at timestamptz not null default now()
);

insert into public.site_metrics (key, visit_count)
values ('aananya_home', 0)
on conflict (key) do nothing;

alter table public.site_metrics enable row level security;

drop policy if exists "Anyone can read site metrics" on public.site_metrics;
create policy "Anyone can read site metrics"
  on public.site_metrics
  for select
  to anon, authenticated
  using (true);

create or replace function public.increment_site_visit(metric_key text default 'aananya_home')
returns bigint
language plpgsql
security definer
set search_path = public
as $$
declare
  new_count bigint;
begin
  insert into public.site_metrics (key, visit_count, updated_at)
  values (metric_key, 1, now())
  on conflict (key) do update
    set visit_count = public.site_metrics.visit_count + 1,
        updated_at = now()
  returning visit_count into new_count;

  return new_count;
end;
$$;

grant execute on function public.increment_site_visit(text) to anon, authenticated;


-- -----------------------------------------------------------------------------
-- 6. VISITOR FEEDBACK SUBMISSIONS (About Us -> Feedback Form, max 2000 chars)
-- -----------------------------------------------------------------------------
create table if not exists public.user_feedback (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  email text not null,
  message text not null check (char_length(message) <= 2000),
  created_at timestamptz not null default now()
);

alter table public.user_feedback enable row level security;

drop policy if exists "Anyone can submit feedback" on public.user_feedback;
create policy "Anyone can submit feedback"
  on public.user_feedback
  for insert
  to anon, authenticated
  with check (char_length(message) <= 2000);


-- -----------------------------------------------------------------------------
-- 7. UNIQUE VISITOR DEDUPLICATION (Anonymous per-browser visitor_id)
-- -----------------------------------------------------------------------------
create table if not exists public.site_unique_visitors (
  metric_key text not null default 'aananya_home',
  visitor_id text not null,
  first_seen_at timestamptz not null default now(),
  last_seen_at timestamptz not null default now(),
  primary key (metric_key, visitor_id)
);

alter table public.site_unique_visitors enable row level security;

create or replace function public.record_unique_visit(
  metric_key text default 'aananya_home',
  p_visitor_id text default ''
)
returns bigint
language plpgsql
security definer
set search_path = public
as $$
declare
  unique_count bigint;
begin
  if p_visitor_id is not null and length(trim(p_visitor_id)) > 0 then
    insert into public.site_unique_visitors (metric_key, visitor_id, first_seen_at, last_seen_at)
    values (metric_key, trim(p_visitor_id), now(), now())
    on conflict (metric_key, visitor_id) do update
      set last_seen_at = now();
  end if;

  select count(*) into unique_count
  from public.site_unique_visitors
  where site_unique_visitors.metric_key = record_unique_visit.metric_key;

  return unique_count;
end;
$$;

grant execute on function public.record_unique_visit(text, text) to anon, authenticated;
