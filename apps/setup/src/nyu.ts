import { loadNyuPoses, NYU_APP_POSES } from '@uwusuite/design';
import { useSyncExternalStore } from 'react';

let loaded = false;
const listeners = new Set<() => void>();

/** Nyu's painted poses come with the release build (a private repository, never in this one). */
export async function loadNyu() {
  loaded = await loadNyuPoses('/nyu/', { app: NYU_APP_POSES.UwUPulse }).catch(() => false);
  for (const listener of listeners) listener();
}

export function useNyuLoaded(): boolean {
  return useSyncExternalStore(
    (listener) => {
      listeners.add(listener);
      return () => listeners.delete(listener);
    },
    () => loaded,
  );
}
