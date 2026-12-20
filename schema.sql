{\rtf1\ansi\ansicpg1252\cocoartf2908
\cocoatextscaling0\cocoaplatform0{\fonttbl\f0\fswiss\fcharset0 Helvetica;}
{\colortbl;\red255\green255\blue255;}
{\*\expandedcolortbl;;}
\paperw11900\paperh16840\margl1440\margr1440\vieww11520\viewh8400\viewkind0
\pard\tx720\tx1440\tx2160\tx2880\tx3600\tx4320\tx5040\tx5760\tx6480\tx7200\tx7920\tx8640\pardirnatural\partightenfactor0

\f0\fs24 \cf0 \
-- ============================================================================\
-- PROMISE TO MY DAUGHTER \'97 CONSOLIDATED SUPABASE POSTGRESQL SCHEMA\
-- ============================================================================\
\
-- 1. EXTENSIONS & ENUMS\
create extension if not exists "pgcrypto";\
\
create type public.child_stage_enum as enum (\
  'expectant_nesting',\
  'survival_vitality',\
  'toddler_1_to_3',\
  'preschool_3_to_6',\
  'connection_legacy'\
);\
\
create type public.pillar_slug_enum as enum (\
  'vitality',\
  'mind',\
  'home',\
  'legacy'\
);\
\
create type public.subscription_tier_enum as enum (\
  'free',\
  'pro_trial',\
  'pro_active'\
);\
\
create type public.rhythm_enum as enum (\
  'daily',\
  'weekly',\
  'as_needed'\
);\
\
create type public.goal_status_enum as enum (\
  'active',\
  'stalled',\
  'experiment',\
  'completed',\
  'archived'\
);\
\
create type public.blocker_tag_enum as enum (\
  'time_chaos',\
  'low_energy',\
  'unclear_how',\
  'home_friction',\
  'too_ambitious'\
);\
\
-- 2. PROFILES (UI Metadata, Entitlements, Trial Guarantee & Stage State)\
create table public.profiles (\
  id uuid primary key references auth.users(id) on delete cascade,\
  display_name text,\
  avatar_url text,\
  settings jsonb not null default '\{"theme": "system", "notifications": true\}'::jsonb,\
\
  child_stage public.child_stage_enum not null default 'toddler_1_to_3',\
  child_birth_date date,\
  rhythm_preference public.rhythm_enum not null default 'as_needed',\
  onboarding_complete boolean not null default false,\
\
  -- Commercial Tier & 14-Day Personalisation Proof Guarantee\
  subscription_tier public.subscription_tier_enum not null default 'free',\
  trial_started_at timestamptz,\
  trial_ends_at timestamptz,\
  trial_journal_days_count integer not null default 0 check (trial_journal_days_count between 0 and 14),\
  trial_report_unlocked boolean not null default false,\
  has_dormant_pro_data boolean not null default false,\
\
  -- Stripe Billing Identifiers (updated strictly via backend webhook / secret key)\
  stripe_customer_id text unique,\
  stripe_subscription_id text unique,\
  stripe_price_id text,\
  current_period_end timestamptz,\
\
  last_active_at timestamptz not null default now(),\
  created_at timestamptz not null default now(),\
  updated_at timestamptz not null default now()\
);\
\
-- Auto-create profile row immediately on Supabase Auth signup\
create or replace function public.handle_new_user()\
returns trigger\
language plpgsql\
security definer\
set search_path = ''\
as $$\
begin\
  insert into public.profiles (id, display_name, avatar_url)\
  values (\
    new.id,\
    new.raw_user_meta_data->>'full_name',\
    new.raw_user_meta_data->>'avatar_url'\
  )\
  on conflict (id) do nothing;\
  return new;\
end;\
$$;\
\
create trigger on_auth_user_created\
  after insert on auth.users\
  for each row execute function public.handle_new_user();\
\
-- 3. MASTER 120-NODE KEY AREAS REFERENCE TABLE\
create table public.key_areas (\
  key_area_id text primary key,\
  stage public.child_stage_enum not null,\
  pillar public.pillar_slug_enum not null,\
  title text not null,\
  core_definition text not null,\
  sort_order smallint not null check (sort_order between 1 and 6)\
);\
\
-- 4. PLAYBOOKS & 7-DAY EXPERIMENT TEMPLATES (Free Generic vs. Pro Key-Area)\
create table public.playbooks (\
  id uuid primary key default gen_random_uuid(),\
  stage public.child_stage_enum not null,\
  pillar public.pillar_slug_enum not null,\
  key_area_id text references public.key_areas(key_area_id) on delete set null, -- NULL = Free stage-generic playbook\
  is_pro_only boolean not null default false,\
  content_type text not null check (content_type in ('guide', 'experiment_7d', 'reset_script')),\
  title text not null,\
  summary text not null,\
  body_markdown text not null,\
  estimated_minutes smallint not null default 3,\
  created_at timestamptz not null default now()\
);\
\
-- 5. FREE-TIER BROAD 4-PILLAR BASELINE ASSESSMENTS (1\'9610 Scale)\
create table public.pillar_baseline_assessments (\
  id uuid primary key default gen_random_uuid(),\
  user_id uuid not null references public.profiles(id) on delete cascade,\
  stage public.child_stage_enum not null,\
  pillar public.pillar_slug_enum not null,\
  score smallint not null check (score between 1 and 10),\
  created_at timestamptz not null default now(),\
  updated_at timestamptz not null default now(),\
  unique (user_id, stage, pillar)\
);\
\
-- 6. PRO-TIER 24-NODE KEY AREA ASSESSMENTS (Priority Stars & Vault Flag)\
create table public.key_area_assessments (\
  id uuid primary key default gen_random_uuid(),\
  user_id uuid not null references public.profiles(id) on delete cascade,\
  key_area_id text not null references public.key_areas(key_area_id) on delete restrict,\
  stage public.child_stage_enum not null,\
  pillar public.pillar_slug_enum not null,\
  baseline_score smallint not null check (baseline_score between 1 and 10),\
  current_score numeric(4,2) not null check (current_score between 1 and 10),\
  is_priority boolean not null default false,\
  is_vaulted boolean not null default false,\
  last_partner_delta numeric(4,2),\
  assessed_at timestamptz not null default now(),\
  updated_at timestamptz not null default now(),\
  unique (user_id, key_area_id)\
);\
\
-- 7. PILLAR GOALS & ANTI-STALL REFRAMING ENGINE (With Soft Delete)\
create table public.pillar_goals (\
  id uuid primary key default gen_random_uuid(),\
  user_id uuid not null references public.profiles(id) on delete cascade,\
  stage public.child_stage_enum not null,\
  pillar public.pillar_slug_enum not null,\
  key_area_id text references public.key_areas(key_area_id) on delete set null,\
  title text not null,\
  progress_pct smallint not null default 0 check (progress_pct between 0 and 100),\
  status public.goal_status_enum not null default 'active',\
\
  -- Zero-Guilt Goal Stall Reframing (Triggers at >= 3)\
  consecutive_stalls smallint not null default 0 check (consecutive_stalls >= 0),\
  last_blocker_tag public.blocker_tag_enum,\
  reframe_count smallint not null default 0,\
  is_vaulted boolean not null default false,\
  deleted_at timestamptz,\
\
  created_at timestamptz not null default now(),\
  updated_at timestamptz not null default now()\
);\
\
-- 8. 7-DAY MICRO-EXPERIMENTS (Spawned from Hub or Stall Reframe)\
create table public.user_experiments (\
  id uuid primary key default gen_random_uuid(),\
  user_id uuid not null references public.profiles(id) on delete cascade,\
  source_goal_id uuid references public.pillar_goals(id) on delete set null,\
  key_area_id text references public.key_areas(key_area_id) on delete set null,\
  pillar public.pillar_slug_enum not null,\
  title text not null,\
  starts_at date not null default current_date,\
  ends_at date not null default (current_date + 7),\
  completed_days smallint not null default 0 check (completed_days between 0 and 7),\
  is_completed boolean not null default false,\
  is_vaulted boolean not null default false,\
  created_at timestamptz not null default now()\
);\
\
-- 9. SYMMETRICAL CO-PARENT SESSIONS & EXCHANGES\
create table public.co_parent_sessions (\
  id uuid primary key default gen_random_uuid(),\
  dad_user_id uuid not null references public.profiles(id) on delete cascade,\
  stage public.child_stage_enum not null,\
  invite_token text not null unique default encode(gen_random_bytes(24), 'hex'),\
  token_expires_at timestamptz not null default (now() + interval '14 days'),\
  partner_submitted_at timestamptz,\
  created_at timestamptz not null default now()\
);\
\
create table public.co_parent_exchanges (\
  id uuid primary key default gen_random_uuid(),\
  session_id uuid not null references public.co_parent_sessions(id) on delete cascade,\
  author_role text not null check (author_role in ('dad', 'partner')),\
  pillar public.pillar_slug_enum not null,\
  key_area_id text references public.key_areas(key_area_id) on delete set null,\
\
  -- Symmetrical Self + Team Calibration (Prevents "Dad-Only Spotlight")\
  self_bandwidth_score smallint not null check (self_bandwidth_score between 1 and 10),\
  team_sync_score smallint not null check (team_sync_score between 1 and 10),\
  appreciation_note text,\
  observation_tag text, -- Neutral tag (e.g., 'shared_load', 'romantic_continuity', 'boundaries')\
\
  created_at timestamptz not null default now()\
);\
\
-- 10. STAGE TRANSITION LOG (Powers Guided Stage-Shift Re-Calibration)\
create table public.stage_transitions (\
  id uuid primary key default gen_random_uuid(),\
  user_id uuid not null references public.profiles(id) on delete cascade,\
  from_stage public.child_stage_enum not null,\
  to_stage public.child_stage_enum not null,\
  recalibration_completed boolean not null default false,\
  transitioned_at timestamptz not null default now()\
);\
\
-- 11. STRIPE WEBHOOK IDEMPOTENCY LOG (Server-Side Only \'97 Zero Client Grants)\
create table public.billing_webhook_events (\
  event_id text primary key,\
  event_type text not null,\
  processed_at timestamptz not null default now()\
);\
\
-- 12. PERFORMANCE INDEXES\
create index idx_playbooks_stage_pillar on public.playbooks (stage, pillar);\
create index idx_playbooks_key_area on public.playbooks (key_area_id);\
create index idx_pillar_baseline_user_id on public.pillar_baseline_assessments (user_id);\
create index idx_key_area_assessments_user_id on public.key_area_assessments (user_id);\
create index idx_key_area_assessments_user_stage on public.key_area_assessments (user_id, stage);\
create index idx_pillar_goals_user_id on public.pillar_goals (user_id);\
create index idx_pillar_goals_user_pillar on public.pillar_goals (user_id, pillar) where deleted_at is null;\
create index idx_user_experiments_user_id on public.user_experiments (user_id);\
create index idx_co_parent_sessions_dad_user_id on public.co_parent_sessions (dad_user_id);\
create index idx_co_parent_sessions_token on public.co_parent_sessions (invite_token);\
create index idx_co_parent_exchanges_session_id on public.co_parent_exchanges (session_id);\
create index idx_stage_transitions_user_id on public.stage_transitions (user_id);\
\
-- 13. UPDATED_AT TRIGGERS\
create or replace function public.handle_updated_at()\
returns trigger\
language plpgsql\
as $$\
begin\
  new.updated_at = now();\
  return new;\
end;\
$$;\
\
create trigger trg_profiles_updated_at before update on public.profiles\
  for each row execute function public.handle_updated_at();\
create trigger trg_pillar_baseline_updated_at before update on public.pillar_baseline_assessments\
  for each row execute function public.handle_updated_at();\
create trigger trg_key_area_assessments_updated_at before update on public.key_area_assessments\
  for each row execute function public.handle_updated_at();\
create trigger trg_pillar_goals_updated_at before update on public.pillar_goals\
  for each row execute function public.handle_updated_at();\
\
-- 14. ENABLE RLS ON EVERY TABLE\
alter table public.profiles enable row level security;\
alter table public.key_areas enable row level security;\
alter table public.playbooks enable row level security;\
alter table public.pillar_baseline_assessments enable row level security;\
alter table public.key_area_assessments enable row level security;\
alter table public.pillar_goals enable row level security;\
alter table public.user_experiments enable row level security;\
alter table public.co_parent_sessions enable row level security;\
alter table public.co_parent_exchanges enable row level security;\
alter table public.stage_transitions enable row level security;\
alter table public.billing_webhook_events enable row level security;\
\
-- 15. EXPLICIT API ROLE GRANTS (2026 Supabase Default-Deny Standard)\
grant select, insert, update on public.profiles to authenticated;\
grant select on public.key_areas to anon, authenticated;\
grant select on public.playbooks to anon, authenticated;\
grant select, insert, update, delete on public.pillar_baseline_assessments to authenticated;\
grant select, insert, update, delete on public.key_area_assessments to authenticated;\
grant select, insert, update, delete on public.pillar_goals to authenticated;\
grant select, insert, update, delete on public.user_experiments to authenticated;\
grant select, insert, update, delete on public.co_parent_sessions to authenticated;\
grant select, insert, update, delete on public.co_parent_exchanges to authenticated;\
grant select, insert, update on public.stage_transitions to authenticated;\
\
-- 16. ROW LEVEL SECURITY POLICIES\
create policy "profiles_select_own" on public.profiles\
  for select to authenticated using ((select auth.uid()) = id);\
create policy "profiles_insert_own" on public.profiles\
  for insert to authenticated with check ((select auth.uid()) = id);\
create policy "profiles_update_own" on public.profiles\
  for update to authenticated using ((select auth.uid()) = id) with check ((select auth.uid()) = id);\
\
create policy "key_areas_select_all" on public.key_areas\
  for select to anon, authenticated using (true);\
\
create policy "playbooks_select_all" on public.playbooks\
  for select to anon, authenticated using (true);\
\
create policy "pillar_baseline_all_own" on public.pillar_baseline_assessments\
  for all to authenticated\
  using ((select auth.uid()) = user_id)\
  with check ((select auth.uid()) = user_id);\
\
create policy "key_area_assessments_all_own" on public.key_area_assessments\
  for all to authenticated\
  using ((select auth.uid()) = user_id)\
  with check ((select auth.uid()) = user_id);\
\
create policy "pillar_goals_all_own" on public.pillar_goals\
  for all to authenticated\
  using ((select auth.uid()) = user_id)\
  with check ((select auth.uid()) = user_id);\
\
create policy "user_experiments_all_own" on public.user_experiments\
  for all to authenticated\
  using ((select auth.uid()) = user_id)\
  with check ((select auth.uid()) = user_id);\
\
create policy "co_parent_sessions_all_own" on public.co_parent_sessions\
  for all to authenticated\
  using ((select auth.uid()) = dad_user_id)\
  with check ((select auth.uid()) = dad_user_id);\
\
create policy "co_parent_exchanges_all_own" on public.co_parent_exchanges\
  for all to authenticated\
  using (\
    session_id in (\
      select id from public.co_parent_sessions where dad_user_id = (select auth.uid())\
    )\
  )\
  with check (\
    session_id in (\
      select id from public.co_parent_sessions where dad_user_id = (select auth.uid())\
    )\
  );\
\
create policy "stage_transitions_all_own" on public.stage_transitions\
  for all to authenticated\
  using ((select auth.uid()) = user_id)\
  with check ((select auth.uid()) = user_id);\
\
-- 17. SECURE RPC FOR PASSWORDLESS PARTNER MAGIC LINK (/partner/:token)\
create or replace function public.get_partner_portal_session(p_token text)\
returns jsonb\
language plpgsql\
security definer\
set search_path = ''\
as $$\
declare\
  v_session record;\
  v_dad_appreciation jsonb;\
begin\
  select id, stage, token_expires_at, partner_submitted_at\
    into v_session\
    from public.co_parent_sessions\
   where invite_token = p_token;\
\
  if not found then\
    return jsonb_build_object('status', 'invalid_token');\
  end if;\
\
  if v_session.token_expires_at < now() then\
    return jsonb_build_object('status', 'token_expired');\
  end if;\
\
  if v_session.partner_submitted_at is not null then\
    return jsonb_build_object('status', 'token_already_submitted');\
  end if;\
\
  select coalesce(jsonb_agg(jsonb_build_object(\
    'pillar', pillar,\
    'appreciation_note', appreciation_note\
  )), '[]'::jsonb)\
    into v_dad_appreciation\
    from public.co_parent_exchanges\
   where session_id = v_session.id\
     and author_role = 'dad'\
     and appreciation_note is not null;\
\
  return jsonb_build_object(\
    'status', 'active',\
    'stage', v_session.stage,\
    'dad_appreciation', v_dad_appreciation\
  );\
end;\
$$;\
\
grant execute on function public.get_partner_portal_session(text) to anon, authenticated;\
\
create or replace function public.submit_partner_symmetrical_pulse(\
  p_token text,\
  p_entries jsonb\
)\
returns jsonb\
language plpgsql\
security definer\
set search_path = ''\
as $$\
declare\
  v_session record;\
  v_entry jsonb;\
begin\
  select id, token_expires_at, partner_submitted_at\
    into v_session\
    from public.co_parent_sessions\
   where invite_token = p_token\
   for update;\
\
  if not found then\
    return jsonb_build_object('ok', false, 'error', 'invalid_token');\
  end if;\
\
  if v_session.token_expires_at < now() then\
    return jsonb_build_object('ok', false, 'error', 'token_expired');\
  end if;\
\
  if v_session.partner_submitted_at is not null then\
    return jsonb_build_object('ok', false, 'error', 'token_already_submitted');\
  end if;\
\
  for v_entry in select * from jsonb_array_elements(p_entries) loop\
    insert into public.co_parent_exchanges (\
      session_id,\
      author_role,\
      pillar,\
      key_area_id,\
      self_bandwidth_score,\
      team_sync_score,\
      appreciation_note,\
      observation_tag\
    ) values (\
      v_session.id,\
      'partner',\
      (v_entry->>'pillar')::public.pillar_slug_enum,\
      nullif(v_entry->>'key_area_id', ''),\
      (v_entry->>'self_bandwidth_score')::smallint,\
      (v_entry->>'team_sync_score')::smallint,\
      nullif(v_entry->>'appreciation_note', ''),\
      nullif(v_entry->>'observation_tag', '')\
    );\
  end loop;\
\
  update public.co_parent_sessions\
     set partner_submitted_at = now()\
   where id = v_session.id;\
\
  return jsonb_build_object('ok', true);\
end;\
$$;\
\
grant execute on function public.submit_partner_symmetrical_pulse(text, jsonb) to anon, authenticated;\
\
-- 18. NON-DESTRUCTIVE DOWNGRADE / VAULT & RESTORE HELPERS (Server-Side Webhook Only)\
create or replace function public.vault_user_pro_data(p_user_id uuid)\
returns void\
language plpgsql\
security definer\
set search_path = ''\
as $$\
begin\
  update public.profiles\
     set subscription_tier = 'free',\
         has_dormant_pro_data = true\
   where id = p_user_id;\
\
  update public.key_area_assessments set is_vaulted = true where user_id = p_user_id;\
  update public.pillar_goals set is_vaulted = true where user_id = p_user_id and key_area_id is not null;\
  update public.user_experiments set is_vaulted = true where user_id = p_user_id;\
end;\
$$;\
\
create or replace function public.restore_user_pro_data(p_user_id uuid)\
returns void\
language plpgsql\
security definer\
set search_path = ''\
as $$\
begin\
  update public.profiles\
     set subscription_tier = 'pro_active',\
         has_dormant_pro_data = false\
   where id = p_user_id;\
\
  update public.key_area_assessments set is_vaulted = false where user_id = p_user_id;\
  update public.pillar_goals set is_vaulted = false where user_id = p_user_id;\
  update public.user_experiments set is_vaulted = false where user_id = p_user_id;\
end;\
$$;\
\
}
