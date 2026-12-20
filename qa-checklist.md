{\rtf1\ansi\ansicpg1252\cocoartf2908
\cocoatextscaling0\cocoaplatform0{\fonttbl\f0\fswiss\fcharset0 Helvetica;}
{\colortbl;\red255\green255\blue255;}
{\*\expandedcolortbl;;}
\paperw11900\paperh16840\margl1440\margr1440\vieww11520\viewh8400\viewkind0
\pard\tx720\tx1440\tx2160\tx2880\tx3600\tx4320\tx5040\tx5760\tx6480\tx7200\tx7920\tx8640\pardirnatural\partightenfactor0

\f0\fs24 \cf0 # Promise To My Daughter \'97 Environment, Test Users & QA Checklist\
\
## 1. Environment Variables & Secrets Checklist\
- [ ] `VITE_SUPABASE_URL` (Frontend `.env` / Lovable secrets)\
- [ ] `VITE_SUPABASE_ANON_KEY` (Frontend `.env` / Lovable secrets)\
- [ ] `SUPABASE_SERVICE_ROLE_KEY` (Edge Functions ONLY \'97 never in frontend!)\
- [ ] `STRIPE_SECRET_KEY` (Edge Functions ONLY)\
- [ ] `STRIPE_WEBHOOK_SECRET` (Edge Functions ONLY)\
- [ ] `STRIPE_PRICE_ID_PRO_MONTHLY` / `STRIPE_PRICE_ID_PRO_ANNUAL`\
\
## 2. Test User Matrix\
| Account Email (Alias) | Tier / State | Purpose |\
| --- | --- | --- |\
| `test+free@yourdomain.com` | `free` | Verify 4-pillar baseline, generic playbooks, unlimited journal |\
| `test+trial1@yourdomain.com` | `pro_trial` (`trial_journal_days_count = 1`) | Verify cold-start fallback & 24-node onboarding |\
| `test+trial14@yourdomain.com` | `pro_trial` (`trial_journal_days_count = 14`) | Verify Day-14 Personalisation Proof Report unlock |\
| `test+pro@yourdomain.com` | `pro_active` | Verify full Key-Area grids, Edge AI, Repair Bridges |\
| `test+vaulted@yourdomain.com` | `free` (`has_dormant_pro_data = true`) | Verify dormant vault badge, intact journal read/write, restore |\
\
## 3. Core Edge-Case QA Checklist\
### Privacy & Storage\
- [ ] Confirm zero raw journal text, Promise letters, or generational notes appear in Supabase table rows.\
- [ ] Confirm `navigator.storage.persist()` is called on authenticated session start.\
- [ ] Confirm account deletion executes `wipeLocalVaultOnAccountDelete()` and clears IndexedDB completely.\
\
### Zero-Guilt & Retention Mechanics\
- [ ] Set `last_active_at` back 8 days \uc0\u8594  verify warm welcome-back banner appears (no red/streak language).\
- [ ] Log 2 journal entries on the same calendar day during `pro_trial` \uc0\u8594  verify `trial_journal_days_count` increments by **1**, not 2.\
- [ ] Tap `No Progress Yet` 3 times on a Pro goal \uc0\u8594  verify `GoalStallReframeDrawer` opens and resets `consecutive_stalls` to `0` after pivot.\
\
### Symmetrical Partner Portal (`/partner/:token`)\
- [ ] Open valid token in Incognito (no login) \uc0\u8594  verify appreciation note displays and pulse submits.\
- [ ] Re-open same submitted token \uc0\u8594  verify `token_already_submitted` state renders cleanly.\
- [ ] Open token with `token_expires_at` in the past \uc0\u8594  verify `token_expired` state renders cleanly.\
\
### Offline & Fallback Behavior\
- [ ] Interrupt a 60s Reset timer mid-way \uc0\u8594  verify `elapsedSeconds` persists locally.\
- [ ] Switch browser to Offline mode \uc0\u8594  verify journal saves locally and goal progress queues in `sync_queue`.\
- [ ] Test on a device/browser without WebGPU \uc0\u8594  verify deterministic rule-based playbook fallback renders with no errors.\
}
