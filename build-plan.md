{\rtf1\ansi\ansicpg1252\cocoartf2908
\cocoatextscaling0\cocoaplatform0{\fonttbl\f0\fmodern\fcharset0 Courier;\f1\froman\fcharset0 Times-Roman;}
{\colortbl;\red255\green255\blue255;\red24\green112\blue43;\red0\green0\blue0;}
{\*\expandedcolortbl;;\cssrgb\c9412\c50196\c21961;\cssrgb\c0\c0\c0;}
\paperw11900\paperh16840\margl1440\margr1440\vieww11520\viewh8400\viewkind0
\deftab720
\pard\pardeftab720\partightenfactor0

\f0\fs29\fsmilli14667 \cf2 \expnd0\expndtw0\kerning0
\outl0\strokewidth0 \strokec2 # Promise To My Daughter \'97 Lovable Phased Build Plan
\f1\fs24 \cf0 \strokec3 \
\

\f0\fs29\fsmilli14667 \cf2 \strokec2 > **Rule:** Never ask Lovable to build all 8 routes in one prompt. Complete each slice, test it in Preview (Mobile `390px` + Desktop), and commit before pasting the next slice.
\f1\fs24 \cf0 \strokec3 \
\

\f0\fs29\fsmilli14667 \cf2 \strokec2 ## Slice 1 \'97 Design System & Navigation Shell (Mocked State)
\f1\fs24 \cf0 \strokec3 \

\f0\fs29\fsmilli14667 \cf2 \strokec2 - **Goal:** Establish tokens, layout wrappers, bottom mobile dock, desktop left rail, and empty route skeletons.
\f1\fs24 \cf0 \strokec3 \

\f0\fs29\fsmilli14667 \cf2 \strokec2 - **Lovable Prompt:**
\f1\fs24 \cf0 \strokec3 \

\f0\fs29\fsmilli14667 \cf2 \strokec2 \'a0\'a0> "Using `AGENTS.md` and `docs/design-system.md`, scaffold the app shell, Tailwind color/font tokens, and routes for `/`, `/auth`, `/onboarding`, `/dashboard`, `/journal`, `/pillars/:slug`, `/vault`, and `/partner/:token`. Include the mobile bottom navigation dock with a centered Unified Journal button and the desktop persistent left rail. Use mocked placeholder cards only\'97no Supabase wiring yet."
\f1\fs24 \cf0 \strokec3 \

\f0\fs29\fsmilli14667 \cf2 \strokec2 - **Exit Check:**
\f1\fs24 \cf0 \strokec3 \

\f0\fs29\fsmilli14667 \cf2 \strokec2 \'a0\'a0- [ ] Colors & typography match `design-system.md`
\f1\fs24 \cf0 \strokec3 \

\f0\fs29\fsmilli14667 \cf2 \strokec2 \'a0\'a0- [ ] Mobile (`390px`) bottom dock and Desktop (`1280px`) left rail switch cleanly
\f1\fs24 \cf0 \strokec3 \

\f0\fs29\fsmilli14667 \cf2 \strokec2 \'a0\'a0- [ ] All 8 routes navigate with zero console errors
\f1\fs24 \cf0 \strokec3 \
\

\f0\fs29\fsmilli14667 \cf2 \strokec2 ## Slice 2 \'97 Onboarding & Stage-Adaptive Dashboard (Mocked State)
\f1\fs24 \cf0 \strokec3 \

\f0\fs29\fsmilli14667 \cf2 \strokec2 - **Goal:** Build the 5-stage diagnostic, Free vs. Pro assessment preview, Promise letter step, and dynamic dashboard hero router.
\f1\fs24 \cf0 \strokec3 \

\f0\fs29\fsmilli14667 \cf2 \strokec2 - **Lovable Prompt:**
\f1\fs24 \cf0 \strokec3 \

\f0\fs29\fsmilli14667 \cf2 \strokec2 \'a0\'a0> "Build `/onboarding` (5 stage cards, zero-guilt rhythm toggle, Free 4-pillar slider mode vs. Pro 24-node tabbed stepper with max 4 priority stars, local Promise letter editor, and goal selector) and `/dashboard` (stage-matched Hero Widget router, 2x2 Pillar grid, 14-day trial progress meter, 7+ day welcome-back banner, and dormant vault banner). Add a temporary dev toggle to preview Free, Trial, Active Pro, and Dormant Vault states."
\f1\fs24 \cf0 \strokec3 \

\f0\fs29\fsmilli14667 \cf2 \strokec2 - **Exit Check:**
\f1\fs24 \cf0 \strokec3 \

\f0\fs29\fsmilli14667 \cf2 \strokec2 \'a0\'a0- [ ] Switching child stages swaps the Hero Widget
\f1\fs24 \cf0 \strokec3 \

\f0\fs29\fsmilli14667 \cf2 \strokec2 \'a0\'a0- [ ] Priority star selector enforces max 4 selections
\f1\fs24 \cf0 \strokec3 \

\f0\fs29\fsmilli14667 \cf2 \strokec2 \'a0\'a0- [ ] Dev tier toggle visibly updates Free vs. Pro UI cleanly
\f1\fs24 \cf0 \strokec3 \
\

\f0\fs29\fsmilli14667 \cf2 \strokec2 ## Slice 3 \'97 Unified Cascade Journal & Tactical Resets
\f1\fs24 \cf0 \strokec3 \

\f0\fs29\fsmilli14667 \cf2 \strokec2 - **Goal:** Implement Mode A (Full 4-Pillar Cascade), Mode B (Single-Pillar Spotlight), and the `z-50` 4-4-6 breathing overlay.
\f1\fs24 \cf0 \strokec3 \

\f0\fs29\fsmilli14667 \cf2 \strokec2 - **Lovable Prompt:**
\f1\fs24 \cf0 \strokec3 \

\f0\fs29\fsmilli14667 \cf2 \strokec2 \'a0\'a0> "Build `/journal` with a mode switcher (`Full 4-Pillar Check-In`, `Single-Pillar Quick Log`, `Tactical Resets`). Use the reset scripts in `docs/content-seed.md` for the full-viewport `z-50` 4-4-6 breathing overlay (`pre_doorway_30s`, `post_yell_repair_60s`, `night_shift_3am`). Include the conditional `GoalStallReframeDrawer` triggered when a goal hits 3 consecutive stalls."
\f1\fs24 \cf0 \strokec3 \

\f0\fs29\fsmilli14667 \cf2 \strokec2 - **Exit Check:**
\f1\fs24 \cf0 \strokec3 \

\f0\fs29\fsmilli14667 \cf2 \strokec2 \'a0\'a0- [ ] Low Vitality score (`<= 3`) reveals symptom chips
\f1\fs24 \cf0 \strokec3 \

\f0\fs29\fsmilli14667 \cf2 \strokec2 \'a0\'a0- [ ] Breathing overlay runs smoothly with pause/resume state
\f1\fs24 \cf0 \strokec3 \

\f0\fs29\fsmilli14667 \cf2 \strokec2 \'a0\'a0- [ ] 3rd `No Progress Yet` tap opens the non-shaming Stall Reframe drawer
\f1\fs24 \cf0 \strokec3 \
\

\f0\fs29\fsmilli14667 \cf2 \strokec2 ## Slice 4 \'97 Supabase Auth, Schema & Dexie Local Vault
\f1\fs24 \cf0 \strokec3 \

\f0\fs29\fsmilli14667 \cf2 \strokec2 - **Goal:** Replace mocked data with real Supabase persistence and encrypted local IndexedDB storage.
\f1\fs24 \cf0 \strokec3 \

\f0\fs29\fsmilli14667 \cf2 \strokec2 - **Lovable Prompt:**
\f1\fs24 \cf0 \strokec3 \

\f0\fs29\fsmilli14667 \cf2 \strokec2 \'a0\'a0> "Connect Supabase using `docs/schema.sql`, `src/types/database.ts`, and `src/db/localVaultDB.ts`. Wire `/auth`, auto-profile creation, `key_areas` reads, `pillar_goals` CRUD, and AES-GCM encrypted local writes for `journal_entries`, `promise_vault`, and `tactical_resets`. Call `ensurePersistentLocalVault()` after login and queue offline numeric updates in `sync_queue`."
\f1\fs24 \cf0 \strokec3 \

\f0\fs29\fsmilli14667 \cf2 \strokec2 - **Exit Check:**
\f1\fs24 \cf0 \strokec3 \

\f0\fs29\fsmilli14667 \cf2 \strokec2 \'a0\'a0- [ ] New signup creates a `profiles` row automatically
\f1\fs24 \cf0 \strokec3 \

\f0\fs29\fsmilli14667 \cf2 \strokec2 \'a0\'a0- [ ] Raw journal text appears ONLY in DevTools \uc0\u8594  IndexedDB, never in Supabase network payloads
\f1\fs24 \cf0 \strokec3 \

\f0\fs29\fsmilli14667 \cf2 \strokec2 \'a0\'a0- [ ] Refreshing the page preserves all local vault entries
\f1\fs24 \cf0 \strokec3 \
\

\f0\fs29\fsmilli14667 \cf2 \strokec2 ## Slice 5 \'97 Entitlement Gating, Pillar Hubs, Partner Portal & Vault
\f1\fs24 \cf0 \strokec3 \

\f0\fs29\fsmilli14667 \cf2 \strokec2 - **Goal:** Lock down Free vs. Pro gating, live Partner RPCs, and non-destructive downgrade behavior.
\f1\fs24 \cf0 \strokec3 \

\f0\fs29\fsmilli14667 \cf2 \strokec2 - **Lovable Prompt:**
\f1\fs24 \cf0 \strokec3 \

\f0\fs29\fsmilli14667 \cf2 \strokec2 \'a0\'a0> "Create `src/lib/entitlements.ts` (`useEntitlements(profile)`) and apply it across `/pillars/:slug` (Free generic playbooks vs. Pro 6-node Key-Area grid + Blind-Spot card + Edge AI Mentor drawer with deterministic fallback), `/vault`, and `/partner/:token` (using `get_partner_portal_session` and `submit_partner_symmetrical_pulse` RPCs). Ensure downgrading sets `isDormant = true` while keeping all `journal_entries` read/write."
\f1\fs24 \cf0 \strokec3 \

\f0\fs29\fsmilli14667 \cf2 \strokec2 - **Exit Check:**
\f1\fs24 \cf0 \strokec3 \

\f0\fs29\fsmilli14667 \cf2 \strokec2 \'a0\'a0- [ ] Free user cannot trigger Edge AI inference
\f1\fs24 \cf0 \strokec3 \

\f0\fs29\fsmilli14667 \cf2 \strokec2 \'a0\'a0- [ ] Expired/used `/partner/:token` displays neutral read-only state
\f1\fs24 \cf0 \strokec3 \

\f0\fs29\fsmilli14667 \cf2 \strokec2 \'a0\'a0- [ ] Downgrading hides Pro UI without deleting any local or cloud rows
\f1\fs24 \cf0 \strokec3 \
}
