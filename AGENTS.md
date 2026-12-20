{\rtf1\ansi\ansicpg1252\cocoartf2908
\cocoatextscaling0\cocoaplatform0{\fonttbl\f0\fswiss\fcharset0 Helvetica;}
{\colortbl;\red255\green255\blue255;}
{\*\expandedcolortbl;;}
\paperw11900\paperh16840\margl1440\margr1440\vieww33540\viewh8400\viewkind0
\pard\tx720\tx1440\tx2160\tx2880\tx3600\tx4320\tx5040\tx5760\tx6480\tx7200\tx7920\tx8640\pardirnatural\partightenfactor0

\f0\fs24 \cf0 \
# AGENTS.md — Promise To My Daughter (System Rules & Project Context)

## 1. Product Vision & Emotional Tone
- **App Name:** Promise To My Daughter
- **Mission:** A calm, restorative, **zero-guilt** personal operating system for fathers across the 5 stages of raising a daughter.
- **Core Philosophy:** Support sustainable presence—never induce shame, anxiety, or hustle-culture guilt.
- **Reference Docs:** Detailed specs live in `docs/` (`design-system.md`, `content-seed.md`, `build-plan.md`, `qa-checklist.md`, and `schema.sql`). Read these for full context without cluttering prompts.

---

## 2. Tech Stack & Routing Conventions
- **Workflow:** **Lovable** (UI scaffolding & Slices 1–3) → **Cursor via GitHub sync** (hardened logic, Dexie/WebCrypto encryption, Stripe webhooks, and RLS testing).
- **Platform:** Mobile-first **PWA** (web-first MVP). Keep backend RPCs and schema platform-agnostic for potential future native expansion.
- **Framework & Routing:** React + **TanStack Start** (TanStack Router under the hood) + TypeScript (strict, **zero `any`**) + Tailwind CSS + shadcn/ui + `lucide-react` + `recharts`.
- **Never install `react-router-dom`.** Use typed TanStack `<Link>` components and `$slug` / `$token` dynamic route params.
- **File-Based Routes (`src/routes/`):**
  - `index.tsx` (`/`) — `PublicLayout`
  - `auth.tsx` (`/auth`) — `AuthSplitLayout`
  - `onboarding.tsx` (`/onboarding`) — `FocusWizardLayout`
  - `_shell.tsx` — Pathless layout wrapper (`AppShellLayout`) rendering `<Outlet />` for:
    - `_shell/dashboard.tsx` (`/dashboard`)
    - `_shell/journal.tsx` (`/journal`)
    - `_shell/pillars.$slug.tsx` (`/pillars/:slug`)
    - `_shell/vault.tsx` (`/vault`)
  - `partner.$token.tsx` (`/partner/:token`) — `CoParentMinimalLayout` (neutral, zero rail/dock)
- **Code Hygiene:** Zero `console.log` statements and zero `any` types. Keep any QA-only helper (such as `RouteMeta`) in a single isolated, removable file.

---

## 3. Privacy & Hybrid-Split Storage Architecture
- **Cloud Database (Supabase / PostgreSQL + RLS):** Store **numeric, enum, and structural metadata only** (`profiles`, `key_areas`, `key_area_assessments`, `pillar_goals`, `playbooks`, `user_experiments`, `co_parent_*`, `billing_webhook_events`, `memory_metadata`).
- **Local Encrypted Vault (Dexie / IndexedDB + WebCrypto AES-GCM):** Store **all sensitive free-text and personal media locally** on the user's device (`journal_entries`, `promise_vault`, `core_memory_media`, `tactical_resets`, `goal_check_ins`, and offline `sync_queue`).
- **Zero-Knowledge Rule:** Never send raw journal text, Promise letters, generational reflections, or unencrypted photos/videos to Supabase tables, logs, or Edge Functions.
- **Core Memory Media Guardrails (PWA):**
  - Compress photos client-side (max `1280px` WebP) before saving to Dexie.
  - Keep video attachments short/lightweight (`15–30s` clip cap or thumbnail-first) for local MVP storage.
  - Optional Pro cloud backup must encrypt media client-side (AES-GCM) before uploading to a private, user-scoped Supabase Storage bucket.
- **Client-Only SSR Guard (TanStack Start):** Because TanStack Start supports SSR, any code accessing **Dexie / IndexedDB (`localVaultDB`)**, **WebCrypto (AES-GCM)**, or `navigator.storage.persist()` MUST execute strictly client-side (inside `useEffect` or client-only components)—never inside SSR loaders, route `beforeLoad` server contexts, or server functions.
- **Vault Lifecycle:** Call `ensurePersistentLocalVault()` after authenticated login. Account deletion must execute `wipeLocalVaultOnAccountDelete()` to clear IndexedDB completely.

---

## 4. Domain Model
- **5 Child Stages (`ChildStage`):**
  1. `expectant_nesting`
  2. `survival_vitality`
  3. `toddler_1_to_3`
  4. `preschool_3_to_6`
  5. `connection_legacy`
- **4 Pillars (`PillarSlug`):** `vitality` (muted sage/teal), `mind` (slate blue), `home` (warm terracotta/ochre), `legacy` (muted plum/dusk).
- **120 Key Areas:** 24 Key Areas per child stage (6 per pillar), seeded in `public.key_areas`.
- **Core Memory Metadata (`milestone_tag`):** `first` | `funny_quote` | `proud_moment` | `ritual` | `letter` | `everyday_magic`.
- **Symmetrical Co-Parenting:** Partner portal (`/partner/:token`) is a two-way calibration check-in (**"Our Family Calibration"**)—never a one-sided scorecard or report on either parent. Expired (`token_expires_at` past) or already-submitted tokens render calm read-only states.

---

## 5. Free vs. Pro Entitlement Gating
Centralize all tier checks in `src/lib/entitlements.ts` (`useEntitlements(profile)`). Never scatter raw tier string checks across components.

- **Free Tier (`free`):**
  - Broad 4-pillar baseline onboarding sliders.
  - Unlimited local encrypted journaling (`journal_entries`) forever.
  - Stage-generic playbooks (`key_area_id = NULL`, `is_pro_only = false`).
  - Static Tactical Resets (4-4-6 breathing ring).
  - **Core Memory Vault (Free):** Text descriptions + compressed local photo attachments stored on-device; starring (`isCoreMemory`) to filter inside `/vault`. Chronological browsing only.
  - No Edge AI inference calls.
- **Pro / Trial Tier (`pro_trial`, `pro_active`):**
  - **14-Day Personalisation Proof Guarantee:** Track unique calendar days logged (`trial_journal_days_count`, max +1 per day). Day 14 unlocks the Cross-Pillar Synthesis Report.
  - Full 24-node onboarding assessment with up to **4 Priority Stars** (`is_priority = true`).
  - Full 6-node Key-Area hubs, Blind-Spot cards, and 7-day Pro experiments (`is_pro_only = true`).
  - Scoped Edge AI Mentor with deterministic rule-based fallback when WebGPU/AI is unavailable.
  - **Core Memory Vault (Pro):** Adds short video clip attachments, milestone tagging, optional client-side encrypted cloud backup, **"This Time Last Month / Year"** resurfacing, and automatic inclusion of starred **Core Memories** inside **Weekly, Monthly & Yearly Reviews**.
- **Goal-Setting & Check-In Loop Gating:**
  - **Free (`free`):** Broad pillar-level goals only (`key_area_id = NULL`), static starter templates or custom titles, and manual journal check-in taps (`Step forward`, `Complete`, `No progress yet`). On completion, suggest another focus in the same pillar or taking a breather. No automated stall interception.
  - **Pro / Trial (`pro_trial`, `pro_active`):** Key-Area linked goals (`key_area_id != NULL`) seeded from the up-to-4 priority-starred areas in Onboarding Gap Radar, editable minimum-viable first steps, low-energy context tagging in `goal_check_ins`, automatic `GoalStallReframeDrawer` at `consecutive_stalls >= 3` (with 1-tap shrink to a 7-day micro-experiment), and ranked next-Key-Area suggestions on completion.
  - **Dormant Vault (`has_dormant_pro_data = true`):** Vault Key-Area goals (`is_vaulted = true`) without deleting them; keep pillar-level goals and all `journal_entries` 100% active and readable/writable. All existing Core Memories, stars, photos, and videos remain **100% viewable and exportable**—never locked behind a paywall.
- **Billing & Non-Destructive Downgrade:** Stripe webhooks (`supabase/functions/stripe-webhook/index.ts`) use `billing_webhook_events` for idempotency and trigger `vault_user_pro_data` on cancellation / `restore_user_pro_data` on resubscription. Never delete user data on downgrade.
- **Anchor of the Day & Sharing Gating (add to Section 5):**
  - **Free (`free`):** Simple past Vault memory resurfacing below the Dashboard grid; single-memory PNG export (`Warm Dark`). No shareable review packs.
  - **Pro / Trial (`pro_trial`, `pro_active`):** Context-aware **"Anchor of the Day"** (switches between *grounding/repair* during rough patches and *proof-of-growth* when steady), single-memory theme toggle (`Warm Dark` / printable `Soft Warm Stone`), and curated **Weekly, Monthly & Yearly Review Share Packs** with one-tap **Partner vs. Family/Friends** privacy toggles.
  - **Snapshot-Only Sharing Rule:** Never expose the live vault or unencrypted media URLs. All sharing generates an explicit, editable client-side snapshot where `Family / Friends` auto-strips private `Mind`/`Vitality` scores, journal reflections, and goal stalls.

- **Dashboard Anchor Placement (add to Section 7):**
  - Keep `/dashboard` above the fold limited to **1 Stage Hero Widget + 2×2 Pillar Grid**. Render **"Today's Anchor"** directly *below* the 2×2 grid as a quiet editorial card with a single shuffle control—never an interrupting popup or modal.

---

## 6. Design System & Zero-Guilt Guardrails
- **Default Theme & Fonts:** Default to **Warm Dark** by applying `class="dark"` on the root `<html>` in SSR markup (prevents a 3 AM light flash on load), with a toggle to **Soft Warm Stone** (light). Use `Fraunces` for headings (`h1–h3`) and `Inter` for body copy (minimum `14px` on mobile).
- **Surface Discipline:** Flat-first cards (`rounded-2xl`, `shadow-none`, subtle `1px` border). Use `shadow-lg` only on the mobile dock, drawers/sheets, and `z-50` Tactical Reset overlays.
- **Hard Prohibitions:**
  - **NO** bright red error badges or destructive alerts (remap `--destructive` to `--status-calm-alert`).
  - **NO** streak counters, flame icons, countdown anxiety timers, or celebratory confetti.
  - **NO** shaming copy (*"missed"*, *"overdue"*, *"failed"*, *"behind"*, or *"0 photos captured this week"*). Use restorative phrasing (*"Welcome back. Pick up right where you are."*).
  - **NO** cluttered above-the-fold dashboard—maximum **1 Stage Hero Widget + 2×2 Pillar Grid** (subtle active goal count line only per pillar tile).

---

## 7. Verified UX & Navigation Conventions
- **Responsive Shell (`AppShellLayout`):**
  - **Mobile (`375px–430px`):** Fixed bottom dock with 5 slots (`Home`, `Hubs`, centered elevated **`Journal`**, `Vault`, `Stage` opening `StageSheet`). Include bottom safe-area padding so the dock never covers content.
  - **Desktop (`1024px+`):** Persistent `240px` left rail (`Dashboard`, `Unified Journal`, `Vitality`, `Mind`, `Home`, `Legacy`, `Promise Vault`) + centered `max-w-5xl` column.
- **Partner Portal Entry:** Keep a calm **"Family Calibration"** link (`/partner/:token`) accessible from the Desktop Rail footer, Mobile `StageSheet`, and `/dashboard` or `/vault`, while keeping `/partner/$token` itself in `CoParentMinimalLayout`.
- **Pillar Hubs (`/pillars/$slug`):** Validate `:slug` (`vitality` | `mind` | `home` | `legacy`) with a calm not-found fallback for invalid slugs. Display in order:
  1. **6-Axis Radar Chart** (matching pillar accent color)
  2. **Active Focus & Goals** (soft cap 1–2 active goals, `+15% Step`, `Mark Complete`, collapsed `Completed Goals` accordion, `+ New Goal` sheet)
  3. **6 Ranked Key Areas** sorted deterministically (**priority-starred first, then lowest score ascending**), each with score badge, priority star, and `+ Start goal` / `Active focus` pill.
- **Legacy Journal Capture (`/journal`):** When `legacy` is active, show a compact **"Capture a Core Memory"** strip with prompt, Photo/Video attach controls, milestone tag chips, and an `--accent-warm` **Star** toggle (`Mark as Core Memory`).
- **Vault & Reviews (`/vault`):** Include filter pills (`All`, `Core Memories ★`, `Photos & Video`, `Letters`). Gate **Weekly Review** behind **`> 3` entries (last 7 days)**, **Monthly Review** behind **`> 10` entries (last 30 days)**, and **Yearly Review** for long-term reflection—weaving up to 1–3 starred Core Memories into Pro review cards.

---

## 8. Phased Build Rules
- Work in discrete **Slices** defined in `docs/build-plan.md`. Never wire Supabase, Dexie, Stripe, or Edge AI until the UI shell and mocked state flows are verified.
- Always present a concise plan of files to create/edit before making code changes.
