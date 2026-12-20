import type { CoreMemoryEntry } from '@/types/memoryVault';
import type { AnchorMode, DailyAnchor } from '@/types/sharing';

export interface AnchorSignalInput {
  /** True if a Tactical Reset was used in the last 48h, or latest mind/vitality <= 3 */
  inRoughPatch: boolean;
  /** Free tier gets simple resurfacing; Pro/Trial gets context-aware grounding vs. growth */
  hasContextAwareAnchor: boolean;
  promiseLetterExcerpt?: string;
  recentRepairQuote?: string;
  completedGoalTitle?: string;
  memories: CoreMemoryEntry[];
  /** Optional offset when dad taps the subtle "Show another" shuffle button */
  shuffleIndex?: number;
}

function pickFrom<T>(items: T[], index = 0): T | undefined {
  if (items.length === 0) return undefined;
  return items[Math.abs(index) % items.length];
}

export function selectDailyAnchor(input: AnchorSignalInput): DailyAnchor | null {
  const {
    inRoughPatch,
    hasContextAwareAnchor,
    promiseLetterExcerpt,
    recentRepairQuote,
    completedGoalTitle,
    memories,
    shuffleIndex = 0,
  } = input;

  const starredMemories = memories.filter((m) => m.isCoreMemory);
  const poolSource = starredMemories.length > 0 ? starredMemories : memories;

  // Free tier: simple resurfacing from past Vault memories
  if (!hasContextAwareAnchor) {
    const picked = pickFrom(poolSource, shuffleIndex);
    if (!picked) return null;
    return {
      id: `free-${picked.id}`,
      mode: 'growth',
      sourceType: 'core_memory',
      heading: 'From Your Vault',
      quote: picked.description,
      subtitle: picked.title ?? new Date(picked.capturedAt).toLocaleDateString('en-GB', {
        day: 'numeric',
        month: 'short',
        year: 'numeric',
      }),
      milestoneTag: picked.milestoneTag,
      thumbnailDataUrl: picked.media[0]?.thumbnailDataUrl,
    };
  }

  // Pro / Trial: context-aware candidate pool
  const mode: AnchorMode = inRoughPatch ? 'grounding' : 'growth';
  const candidates: DailyAnchor[] = [];

  if (mode === 'grounding') {
    if (promiseLetterExcerpt) {
      candidates.push({
        id: 'anchor-promise-letter',
        mode: 'grounding',
        sourceType: 'promise_letter',
        heading: 'Remember Your Promise',
        quote: promiseLetterExcerpt,
        subtitle: 'From your Promise Letter',
        pillar: 'legacy',
      });
    }
    if (recentRepairQuote) {
      candidates.push({
        id: 'anchor-repair',
        mode: 'grounding',
        sourceType: 'repair_entry',
        heading: 'You Have Repaired Before',
        quote: recentRepairQuote,
        subtitle: 'A steady moment you logged',
        pillar: 'mind',
      });
    }
  } else {
    if (completedGoalTitle) {
      candidates.push({
        id: 'anchor-goal',
        mode: 'growth',
        sourceType: 'completed_goal',
        heading: 'Proof You Are Moving Forward',
        quote: completedGoalTitle,
        subtitle: 'Completed focus',
      });
    }
  }

  // Add starred Core Memories into either mode
  for (const memory of poolSource.slice(0, 3)) {
    candidates.push({
      id: `anchor-mem-${memory.id}`,
      mode,
      sourceType: 'core_memory',
      heading: mode === 'grounding' ? 'Who You Are Showing Up For' : 'A Moment Worth Keeping',
      quote: memory.description,
      subtitle: memory.title ?? new Date(memory.capturedAt).toLocaleDateString('en-GB', {
        day: 'numeric',
        month: 'short',
        year: 'numeric',
      }),
      pillar: 'legacy',
      milestoneTag: memory.milestoneTag,
      thumbnailDataUrl: memory.media[0]?.thumbnailDataUrl,
    });
  }

  return pickFrom(candidates, shuffleIndex) ?? null;
}
