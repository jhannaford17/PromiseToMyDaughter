{\rtf1\ansi\ansicpg1252\cocoartf2908
\cocoatextscaling0\cocoaplatform0{\fonttbl\f0\fswiss\fcharset0 Helvetica;}
{\colortbl;\red255\green255\blue255;}
{\*\expandedcolortbl;;}
\paperw11900\paperh16840\margl1440\margr1440\vieww33540\viewh8400\viewkind0
\pard\tx720\tx1440\tx2160\tx2880\tx3600\tx4320\tx5040\tx5760\tx6480\tx7200\tx7920\tx8640\pardirnatural\partightenfactor0

\f0\fs24 \cf0 \
# Promise To My Daughter \'97 Project Context & System Rules\
\
## 1. Product Identity & Core Philosophy\
- **App Name:** Promise To My Daughter (guilt-free, stage-adaptive fatherhood operating system).\
- **Zero-Guilt Rule:** NEVER build streak counters, broken-streak alerts, red warning badges for missed days, or shame-based copy. Use calm, restorative language (e.g., "Welcome back. Pick up right where you are.").\
- **Symmetrical Co-Parent Rule:** NEVER frame the partner portal (`/partner/:token`) as a one-sided "dad report card." Both dad and partner reflect on their own bandwidth (`self_bandwidth_score`) and team sync (`team_sync_score`).\
- **Domain Vocabulary:**\
  - **5 Stages (`ChildStage`):** `expectant_nesting`, `survival_vitality`, `toddler_1_to_3`, `preschool_3_to_6`, `connection_legacy`.\
  - **4 Pillars (`PillarSlug`):** `vitality`, `mind`, `home`, `legacy`.\
  - **120 Key Areas:** 5 stages \'d7 4 pillars \'d7 6 stage-specific Key Areas (`public.key_areas`).\
  - **Dual-Mode Journal:** Full 4-Pillar Cascade (`Vitality -> Mind -> Home -> Legacy`), Single-Pillar Spotlight, and Tactical Resets (`pre_doorway_30s`, `post_yell_repair_60s`, `night_shift_3am`).\
\
## 2. Tech Stack & Conventions\
- **Frontend:** React + Vite + TypeScript (strict) + Tailwind CSS + shadcn/ui + React Router.\
- **Backend:** Supabase (PostgreSQL, Auth, RLS, Deno Edge Functions, Realtime).\
- **Local Vault:** Dexie 4 (`src/db/localVaultDB.ts`) using IndexedDB + WebCrypto AES-GCM encryption.\
- **Directory Structure:**\
  - `src/types/database.ts` \'97 Supabase table & enum TypeScript interfaces.\
  - `src/db/localVaultDB.ts` \'97 Dexie schema, `ensurePersistentLocalVault()`, and `wipeLocalVaultOnAccountDelete()`.\
  - `src/lib/entitlements.ts` \'97 Single source of truth for Free vs. Pro gating.\
  - `src/lib/aiEngine.ts` \'97 Hybrid Edge AI runner + deterministic fallback matcher.\
  - `src/components/` \'97 Reusable UI and domain widgets.\
  - `src/pages/` \'97 Route views (`/`, `/auth`, `/onboarding`, `/dashboard`, `/journal`, `/pillars/:slug`, `/vault`, `/partner/:token`).\
- **Code Quality:** No `console.log` statements, no `any` types, no deprecated React patterns, and no `service_role` keys anywhere in client code. Always use explicit TypeScript interfaces from `src/types/database.ts`.\
\
## 3. Privacy & Hybrid-Split Storage Rules (NON-NEGOTIABLE)\
- **Local-Only (IndexedDB via Dexie \'97 NEVER upload to Supabase):**\
  - Raw journal reflections (`journal_entries`), generational notes (`generational_reflections`), Promise letters (`promise_vault`), Edge AI memory chunks (`local_ai_memory`), cached Repair Bridges (`perception_gap_bridges`), goal blocker history (`goal_check_ins`), and WebCrypto salt/canary (`encryption_meta`).\
  - Every `encrypted*` payload must be AES-GCM encrypted client-side before writing.\
- **Cloud-Sync (Supabase \'97 structured numeric/enum metadata only):**\
  - `profiles`, `key_areas` (read-only), `playbooks` (read-only), `pillar_baseline_assessments`, `key_area_assessments`, `pillar_goals`, `user_experiments`, `co_parent_sessions`, `co_parent_exchanges`, `stage_transitions`.\
- **RLS & Security:**\
  - NEVER expose `public.profiles` across users; enforce `(select auth.uid()) = id`.\
  - Partner portal (`/partner/:token`) MUST use the `get_partner_portal_session` and `submit_partner_symmetrical_pulse` RPCs. NEVER add broad `anon` SELECT/INSERT policies on co-parent tables.\
  - Never mutate `subscription_tier` or `stripe_*` fields from client code; only backend webhooks (verified via `billing_webhook_events`) may transition paid subscriptions.\
- **Account Deletion (UK GDPR):** Deleting an account MUST call `wipeLocalVaultOnAccountDelete()` alongside Supabase account deletion.\
- **Offline Queue:** When offline, queue numeric goal/stall/score updates in `vaultDB.sync_queue` with `status: 'pending'` so journaling never fails.\
\
## 4. Free vs. Pro Entitlement Gating\
Centralize all checks in `useEntitlements(profile)` (`src/lib/entitlements.ts`):\
- `isPro = profile.subscription_tier === 'pro_trial' || profile.subscription_tier === 'pro_active'`\
- `isTrial = profile.subscription_tier === 'pro_trial'`\
- `hasDormantVault = profile.has_dormant_pro_data === true`\
- **Goal-Setting & Check-In Loop Gating:**\
  - **Free (`free`):** Broad pillar-level goals only (`key_area_id = NULL`), static starter templates or custom titles, manual journal check-in taps (`Step forward`, `Complete`, `No progress yet`). On completion, suggest another focus in the same pillar or taking a breather. No automated stall interception.\
  - **Pro / Trial (`pro_trial`, `pro_active`):** Key-Area linked goals (`key_area_id != NULL`) seeded from the up-to-4 priority-starred areas in Onboarding Gap Radar, editable minimum-viable first steps, low-energy context tagging in `goal_check_ins`, automatic `GoalStallReframeDrawer` at `consecutive_stalls >= 3` (with 1-tap shrink to a 7-day micro-experiment), and ranked next-Key-Area suggestions on completion.\
  - **Dormant Vault (`has_dormant_pro_data = true`):** Vault Key-Area goals (`is_vaulted = true`) without deleting them; keep pillar-level goals and all `journal_entries` 100% active and readable/writable.\
\
Enforce these boundaries consistently:\
- **Onboarding (`/onboarding`):**\
  - Free: 4 broad pillar sliders (`pillar_baseline_assessments`).\
  - Pro / Trial: 24-node Key-Area stepper (`key_area_assessments`) + Gap Radar + max 4 Priority Stars (`is_priority: true`).\
- **Unified Journal (`/journal`):**\
  - Free: Unlimited Full 4-Pillar & Single-Pillar read/write forever + static 30s/60s resets.\
  - Pro / Trial: Edge AI Cascade Synthesis, context-aware resets, inline goal auto-sync, and `GoalStallReframeDrawer` (triggers when `consecutive_stalls >= 3`).\
- **Pillar Hubs (`/pillars/:slug`):**\
  - Free: Stage-generic `playbooks` (`key_area_id IS NULL`) + calm locked preview card.\
  - Pro / Trial: 6-Node Key-Area Grid, Cross-Pillar Blind-Spot Card, priority-ranked playbooks, 7-day experiments, Guided Stage-Shift Re-Calibration, and Scoped Edge AI Mentor drawer.\
- **Partner Loop (`/partner/:token` & `/journal`):**\
  - Free: Mutual appreciation notes + 4-pillar pulse scores.\
  - Pro / Trial: Symmetrical Perception Gap & Repair Translator (3-step Safe Conversation Bridge triggered when self vs. partner ratings diverge by `>= 3` points).\
- **Promise Vault (`/vault`):**\
  - Free: Chronological encrypted journal & Promise letters.\
  - Pro / Trial: AI Legacy Synthesis (draft milestone letters).\
- **14-Day Personalisation Proof Guarantee:**\
  - During `pro_trial`, increment `trial_journal_days_count` (0..14) deduplicated strictly by `entryDate` (`YYYY-MM-DD`).\
  - At `14`, unlock the Day-14 Cross-Pillar Synthesis Report (`trial_report_unlocked = true`).\
\
## 5. Non-Destructive Downgrade & Local Dormant Vault\
- **Zero Data Deletion:** When a 14-day trial expires or a paid Pro subscription cancels (`subscription_tier` -> `'free'`, `has_dormant_pro_data = true`), NEVER delete rows from `key_area_assessments`, `pillar_goals`, `user_experiments`, or any IndexedDB table.\
- Set `pro_vault_meta.isDormant = true` and call `ensurePersistentLocalVault()` (`navigator.storage.persist()`).\
- Free users ALWAYS retain 100% read/write access to all written `journal_entries`.\
- Show a calm `"Pro History Safely Vaulted on This Device"` badge/banner in `/dashboard`, `/vault`, and `/pillars/:slug`.\
- Upon resubscription (`pro_active`), flip `isDormant = false` and immediately re-hydrate all vaulted Pro history without re-onboarding.\
\
## 6. Hybrid AI Architecture Rules\
- **Execution Guard:** Before invoking any SLM/Edge AI inference, check `entitlements.canUseEdgeAI`. If `false`, bypass inference silently and render deterministic Free content.\
- **Context Assembly:** Inject `child_stage` archetype directive + `priority_key_areas` + `largest_gap_areas` + `partner_gap_areas`.\
  - Fallback 1: If no priorities starred, default to top 2 lowest-scoring assessment areas.\
  - Fallback 2: If no partner submission exists, omit partner gap references cleanly.\
- **Cold-Start & No-WebGPU Fallback:**\
  - If `< 3` journal entries exist, Blind-Spot cards fall back to onboarding 24-node Gap Analysis.\
  - If local SLM is unsupported or downloading (`aiStatus !== 'ready'`), seamlessly route to a deterministic rule-based playbook matcher using `child_stage` + `priority_key_areas`.\
\
## 7. UI/UX & Responsive Standards\
- **Tone:** Calm, grounded, warm, practical\'97no toxic hustle language or clinical jargon.\
- **Mobile (`375px\'96430px`):** Bottom navigation dock with centered 1-tap Unified Journal trigger; 2\'d72 Pillar grid above the fold on `/dashboard`; horizontal swipeable strip for the 6 Key-Area tiles on `/pillars/:slug`.\
- **Desktop (`1024px+`):** Persistent left nav rail (`Dashboard`, `Journal`, `Vitality`, `Mind`, `Home`, `Legacy`, `Vault`); 3\'d72 Key-Area grid on `/pillars/:slug`; right-hand drawer for Scoped Edge AI Mentor.\
- **Emergency Resets:** Always render as a full-viewport (`z-50`) distraction-free overlay with a 4-4-6 breathing ring and persist `elapsedSeconds` locally if interrupted.\
\
}
