// Install when wiring real export: npm install modern-screenshot
import { domToBlob } from 'modern-screenshot';
import type { ShareAudience, ShareSnapshotPayload } from '@/types/sharing';

/**
 * Strips all private scores, reflections, and partner-only notes
 * when exporting for Family / Friends.
 */
export function applySharePrivacyFilter(
  payload: ShareSnapshotPayload,
  audience: ShareAudience
): ShareSnapshotPayload {
  if (audience === 'partner') {
    return { ...payload, audience: 'partner' };
  }
  return {
    contentType: payload.contentType,
    audience: 'family_friends',
    theme: payload.theme,
    stage: payload.stage,
    periodLabel: payload.periodLabel,
    headline: payload.headline,
    memories: payload.memories,
    partnerOnly: undefined, // guaranteed stripped
  };
}

export async function shareOrDownloadCard(
  element: HTMLElement,
  fileName: string,
  title: string
): Promise<'shared' | 'downloaded' | 'cancelled'> {
  // Strictly client-side guard
  if (typeof window === 'undefined') {
    return 'cancelled';
  }

  const blob = await domToBlob(element, {
    scale: 2,
    type: 'image/png',
  });

  if (!blob) {
    throw new Error('Could not render share card image.');
  }

  const file = new File([blob], fileName, { type: 'image/png' });

  // Feature-detect Web Share API Level 2 file sharing synchronously
  if (
    typeof navigator !== 'undefined' &&
    typeof navigator.share === 'function' &&
    typeof navigator.canShare === 'function' &&
    navigator.canShare({ files: [file] })
  ) {
    try {
      await navigator.share({ title, files: [file] });
      return 'shared';
    } catch (err: unknown) {
      if (err instanceof DOMException && err.name === 'AbortError') {
        return 'cancelled';
      }
      // Fall through to PNG download if share target fails
    }
  }

  // Universal fallback: PNG download (Desktop Firefox, unsupported WebViews)
  const url = URL.createObjectURL(blob);
  const link = document.createElement('a');
  link.href = url;
  link.download = fileName;
  document.body.appendChild(link);
  link.click();
  document.body.removeChild(link);
  URL.revokeObjectURL(url);

  return 'downloaded';
}
