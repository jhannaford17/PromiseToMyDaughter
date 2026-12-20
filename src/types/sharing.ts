import type { ChildStage, PillarSlug } from './database';
import type { MilestoneTag } from './memoryVault';

/** Anchor of the Day mode selected client-side from recent bandwidth */
export type AnchorMode = 'grounding' | 'growth';

export type AnchorSourceType =
  | 'promise_letter'
  | 'repair_entry'
  | 'core_memory'
  | 'completed_goal';

export interface DailyAnchor {
  id: string;
  mode: AnchorMode;
  sourceType: AnchorSourceType;
  heading: string;        // e.g. "A Steady Reminder" or "Proof You Are Growing"
  quote: string;
  subtitle?: string;      // e.g. formatted date or milestone label
  pillar?: PillarSlug;
  milestoneTag?: MilestoneTag;
  thumbnailDataUrl?: string;
}

/** Audience privacy presets for snapshot-only sharing */
export type ShareAudience = 'partner' | 'family_friends';

export type ShareContentType =
  | 'single_memory'
  | 'weekly_review'
  | 'monthly_review'
  | 'yearly_review';

export type ShareCardTheme = 'warm_dark' | 'soft_warm_stone';

export interface ShareSnapshotPayload {
  contentType: ShareContentType;
  audience: ShareAudience;
  theme: ShareCardTheme;
  stage: ChildStage;
  periodLabel: string;    // e.g. "Dec 14–20, 2026" or "2026 Recap"
  headline: string;
  /** Included for both audiences */
  memories: Array<{
    title?: string;
    description: string;
    milestoneTag?: MilestoneTag;
    thumbnailDataUrl?: string;
    capturedAt: string;
  }>;
  /** Included for Partner ONLY — auto-stripped for Family / Friends */
  partnerOnly?: {
    appreciationNote?: string;
    teamHighlights?: string[];
    pillarSummary?: Partial<Record<PillarSlug, number>>;
  };
}
