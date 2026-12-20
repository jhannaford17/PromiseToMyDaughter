{\rtf1\ansi\ansicpg1252\cocoartf2908
\cocoatextscaling0\cocoaplatform0{\fonttbl\f0\fswiss\fcharset0 Helvetica;}
{\colortbl;\red255\green255\blue255;}
{\*\expandedcolortbl;;}
\paperw11900\paperh16840\margl1440\margr1440\vieww11520\viewh8400\viewkind0
\pard\tx720\tx1440\tx2160\tx2880\tx3600\tx4320\tx5040\tx5760\tx6480\tx7200\tx7920\tx8640\pardirnatural\partightenfactor0

\f0\fs24 \cf0 \
-- ============================================================================
-- Promise To My Daughter — Consolidated Supabase Schema (Hybrid-Split Model)
-- Cloud stores metadata/enums/scores ONLY. Raw text & unencrypted media stay
-- locally in Dexie/IndexedDB (AES-GCM encrypted).
-- ============================================================================

create extension if not exists "pgcrypto";

-- 1. ENUMS
create type public.child_stage as enum (
  'expectant_nesting',
  'survival_vitality',
  'toddler_1_to_3',
  'preschool_3_to_6',
  'connection_legacy'
);

create type public.pillar_slug as enum ('vitality', 'mind', 'home', 'legacy');
create type public.subscription_tier as enum ('free', 'pro_trial', 'pro_active');
create type public.checkin_rhythm as enum ('daily', 'weekly', 'as_needed');
create type public.goal_status as enum ('active', 'stalled', 'experiment', 'completed', 'archived');
create type public.blocker_tag as enum (
  'time_chaos',
  'low_energy',
  'unclear_how',
  'home_friction',
  'too_ambitious'
);
create type public.milestone_tag as enum (
  'first',
  'funny_quote',
  'proud_moment',
  'ritual',
  'letter',
  'everyday_magic'
);

-- 2. PROFILES (auto-created on auth.users signup)
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  child_stage public.child_stage not null default 'toddler_1_to_3',
  rhythm public.checkin_rhythm not null default 'daily',

  -- Billing & Trial State
  subscription_tier public.subscription_tier not null default 'free',
  has_dormant_pro_data boolean not null default false,
  stripe_customer_id text unique,
  stripe_subscription_id text,
  stripe_price_id text,
  current_period_end timestamptz,
  trial_started_at timestamptz,
  trial_ends_at timestamptz,
  trial_journal_days_count integer not null default 0,
  last_trial_log_date date,

  -- Zero-guilt retention tracking
  last_active_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 3. KEY AREAS (120 static nodes: 5 stages x 4 pillars x 6 nodes)
create table public.key_areas (
  id text primary key,
  stage public.child_stage not null,
  pillar public.pillar_slug not null,
  title text not null,
  short_description text not null,
  sort_order smallint not null check (sort_order between 1 and 6)
);
create index idx_key_areas_stage_pillar on public.key_areas(stage, pillar);

-- 4. KEY AREA ASSESSMENTS (Pro 24-node ratings + max 4 priority stars)
create table public.key_area_assessments (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  key_area_id text not null references public.key_areas(id) on delete cascade,
  score smallint not null check (score between 1 and 10),
  is_priority boolean not null default false,
  is_vaulted boolean not null default false,
  updated_at timestamptz not null default now(),
  unique (user_id, key_area_id)
);
create index idx_kaa_user_id on public.key_area_assessments(user_id);
create index idx_kaa_key_area_id on public.key_area_assessments(key_area_id);

-- 5. PILLAR GOALS (key_area_id NULL = Free pillar-level; non-null = Pro Key-Area)
create table public.pillar_goals (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  pillar public.pillar_slug not null,
  key_area_id text references public.key_areas(id) on delete set null,
  title text not null,
  progress_pct smallint not null default 0 check (progress_pct between 0 and 100),
  status public.goal_status not null default 'active',
  consecutive_stalls smallint not null default 0,
  last_blocker_tag public.blocker_tag,
  is_vaulted boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index idx_pillar_goals_user_id on public.pillar_goals(user_id);
create index idx_pillar_goals_key_area_id on public.pillar_goals(key_area_id);

-- 6. PLAYBOOKS & EXPERIMENTS (Free stage-generic vs. Pro Key-Area 7-day guides)
create table public.playbooks (
  id uuid primary key default gen_random_uuid(),
  stage public.child_stage not null,
  pillar public.pillar_slug not null,
  key_area_id text references public.key_areas(id) on delete set null,
  title text not null,
  summary text not null,
  body_markdown text not null,
  estimated_minutes smallint not null default 2,
  is_pro_only boolean not null default false,
  created_at timestamptz not null default now()
);
create index idx_playbooks_stage_pillar on public.playbooks(stage, pillar);

create table public.user_experiments (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  playbook_id uuid references public.playbooks(id) on delete set null,
  goal_id uuid references public.pillar_goals(id) on delete set null,
  key_area_id text references public.key_areas(id) on delete set null,
  status text not null default 'active' check (status in ('active', 'completed', 'paused')),
  is_vaulted boolean not null default false,
  started_at timestamptz not null default now(),
  completed_at timestamptz
);
create index idx_user_experiments_user_id on public.user_experiments(user_id);

-- 7. CORE MEMORY METADATA (ZERO raw text, ZERO unencrypted media)
create table public.memory_metadata (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  local_entry_id text not null,
  stage public.child_stage not null,
  has_photo boolean not null default false,
  has_video boolean not null default false,
  is_core_memory boolean not null default false,
  milestone_tag public.milestone_tag,
  encrypted_storage_path text,
  captured_at timestamptz not null default now(),
  unique (user_id, local_entry_id)
);
create index idx_memory_metadata_user_id on public.memory_metadata(user_id);
create index idx_memory_metadata_captured_at on public.memory_metadata(user_id, captured_at desc);

-- 8. SYMMETRICAL CO-PARENT PORTAL (/partner/:token)
create table public.co_parent_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  token text not null unique default encode(gen_random_bytes(24), 'hex'),
  dad_appreciation_note text,
  token_expires_at timestamptz not null default (now() + interval '14 days'),
  submitted_at timestamptz,
  created_at timestamptz not null default now()
);
create index idx_co_parent_sessions_user_id on public.co_parent_sessions(user_id);
create index idx_co_parent_sessions_token on public.co_parent_sessions(token);

create table public.co_parent_pulses (
  id uuid primary key default gen_random_uuid(),
  session_id uuid not null unique references public.co_parent_sessions(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  partner_self_bandwidth smallint not null check (partner_self_bandwidth between 1 and 10),
  partner_team_sync smallint not null check (partner_team_sync between 1 and 10),
  partner_appreciation_note text,
  created_at timestamptz not null default now()
);
create index idx_co_parent_pulses_user_id on public.co_parent_pulses(user_id);

-- 9. STRIPE WEBHOOK IDEMPOTENCY (server-side service_role only)
create table public.billing_webhook_events (
  event_id text primary key,
  event_type text not null,
  processed_at timestamptz not null default now()
);

-- ============================================================================
-- TRIGGERS & RPC FUNCTIONS
-- ============================================================================

-- Auto-create profile row when a user signs up
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles (id)
  values (new.id)
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Non-destructive downgrade (called by Stripe webhook service_role)
create or replace function public.vault_user_pro_data(p_user_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
begin
  update public.key_area_assessments set is_vaulted = true where user_id = p_user_id;
  update public.pillar_goals set is_vaulted = true where user_id = p_user_id and key_area_id is not null;
  update public.user_experiments set is_vaulted = true where user_id = p_user_id;
  update public.profiles
     set subscription_tier = 'free',
         has_dormant_pro_data = true,
         updated_at = now()
   where id = p_user_id;
end;
$$;

-- Restore vaulted Pro history on resubscription
create or replace function public.restore_user_pro_data(p_user_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
begin
  update public.key_area_assessments set is_vaulted = false where user_id = p_user_id;
  update public.pillar_goals set is_vaulted = false where user_id = p_user_id;
  update public.user_experiments set is_vaulted = false where user_id = p_user_id;
  update public.profiles
     set subscription_tier = 'pro_active',
         has_dormant_pro_data = false,
         updated_at = now()
   where id = p_user_id;
end;
$$;

-- Lock vault/restore RPCs to service_role only (never callable from browser)
revoke execute on function public.vault_user_pro_data(uuid) from public, anon, authenticated;
revoke execute on function public.restore_user_pro_data(uuid) from public, anon, authenticated;

-- Partner Portal RPCs (token-scoped, safe for unauthenticated /partner/:token)
create or replace function public.get_partner_portal_session(p_token text)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_session public.co_parent_sessions;
begin
  select * into v_session from public.co_parent_sessions where token = p_token;
  if not found then
    return jsonb_build_object('status', 'not_found');
  elsif v_session.submitted_at is not null then
    return jsonb_build_object('status', 'token_already_submitted');
  elsif v_session.token_expires_at < now() then
    return jsonb_build_object('status', 'token_expired');
  end if;
  return jsonb_build_object(
    'status', 'valid',
    'dad_appreciation_note', v_session.dad_appreciation_note,
    'expires_at', v_session.token_expires_at
  );
end;
$$;

create or replace function public.submit_partner_symmetrical_pulse(
  p_token text,
  p_self_bandwidth smallint,
  p_team_sync smallint,
  p_appreciation_note text default null
)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_session public.co_parent_sessions;
begin
  select * into v_session from public.co_parent_sessions where token = p_token for update;
  if not found then
    return jsonb_build_object('status', 'not_found');
  elsif v_session.submitted_at is not null then
    return jsonb_build_object('status', 'token_already_submitted');
  elsif v_session.token_expires_at < now() then
    return jsonb_build_object('status', 'token_expired');
  end if;

  insert into public.co_parent_pulses (
    session_id, user_id, partner_self_bandwidth, partner_team_sync, partner_appreciation_note
  ) values (
    v_session.id, v_session.user_id, p_self_bandwidth, p_team_sync, p_appreciation_note
  );

  update public.co_parent_sessions set submitted_at = now() where id = v_session.id;
  return jsonb_build_object('status', 'submitted');
end;
$$;

-- ============================================================================
-- ROW LEVEL SECURITY (RLS) + EXPLICIT GRANTS
-- ============================================================================

alter table public.profiles enable row level security;
alter table public.key_areas enable row level security;
alter table public.key_area_assessments enable row level security;
alter table public.pillar_goals enable row level security;
alter table public.playbooks enable row level security;
alter table public.user_experiments enable row level security;
alter table public.memory_metadata enable row level security;
alter table public.co_parent_sessions enable row level security;
alter table public.co_parent_pulses enable row level security;
alter table public.billing_webhook_events enable row level security;

revoke all on all tables in schema public from anon, authenticated;

-- Public read-only reference catalog
grant select on public.key_areas, public.playbooks to anon, authenticated;
create policy "Public read key_areas" on public.key_areas
  for select to anon, authenticated using (true);
create policy "Public read playbooks" on public.playbooks
  for select to anon, authenticated using (true);

-- Authenticated user-owned tables
grant select, update on public.profiles to authenticated;
create policy "Users view own profile" on public.profiles
  for select to authenticated using ((select auth.uid()) = id);
create policy "Users update own profile" on public.profiles
  for update to authenticated using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

grant select, insert, update, delete on
  public.key_area_assessments,
  public.pillar_goals,
  public.user_experiments,
  public.memory_metadata,
  public.co_parent_sessions
to authenticated;

create policy "Own key_area_assessments" on public.key_area_assessments
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "Own pillar_goals" on public.pillar_goals
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "Own user_experiments" on public.user_experiments
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "Own memory_metadata" on public.memory_metadata
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "Own co_parent_sessions" on public.co_parent_sessions
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

grant select on public.co_parent_pulses to authenticated;
create policy "Own co_parent_pulses select" on public.co_parent_pulses
  for select to authenticated using ((select auth.uid()) = user_id);
