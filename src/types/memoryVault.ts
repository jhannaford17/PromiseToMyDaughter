import type { ChildStage } from './database';

export type MemoryMediaType = 'photo' | 'video';

export type MilestoneTag =
  | 'first'
  | 'funny_quote'
  | 'proud_moment'
  | 'ritual'
  | 'letter'
  | 'everyday_magic';

export interface CoreMemoryMedia {
  id: string;
  entryId: string;
  mediaType: MemoryMediaType;
  /** Compressed WebP photo or short clip stored locally in Dexie/IndexedDB */
  blobLocal?: Blob;
  /** Lightweight data URL for fast preview cards in /vault and reviews */
  thumbnailDataUrl?: string;
  /** Duration in seconds for short video clips (target <= 30s) */
  durationSec?: number;
  /** Optional Pro client-side AES-GCM encrypted Supabase Storage path */
  encryptedStoragePath?: string;
  createdAt: string;
}

export interface CoreMemoryEntry {
  id: string;
  stage: ChildStage;
  title?: string;
  description: string;
  isCoreMemory: boolean;
  milestoneTag?: MilestoneTag;
  media: CoreMemoryMedia[];
  capturedAt: string;
}

export const MILESTONE_TAG_LABELS: Record<MilestoneTag, string> = {
  first: 'First',
  funny_quote: 'Funny Quote',
  proud_moment: 'Proud Moment',
  ritual: 'Daily Ritual',
  letter: 'Letter',
  everyday_magic: 'Everyday Magic',
};
