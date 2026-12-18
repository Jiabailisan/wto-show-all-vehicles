export interface DecorShopView {
  price?(kind: string, key: string): unknown;
  all?(): Iterable<{ kind: string; key: string }>;
}

export interface UnlockShopView {
  typeOf?(id: string): string | undefined;
}

const RESOURCE_KINDS = ['skin', 'decal', 'attachable'];
const UNLOCK_TYPES = new Map<string, readonly string[]>([
  ['title', ['title']],
  ['pilot', ['pilot']],
  ['frame', ['frame']],
  ['medal', ['medal']],
  ['flag', ['flag', 'ship_flag', 'award']],
  ['background', ['background', 'profile_background']],
]);

// Stock 2.63 ship_flags.blk: these six awards do not use the usual ship_flag_ prefix.
const LEGACY_FLAGS = new Set([
  'flag_italy_05', 'flag_ussr_victory_01', 'flag_d_day_anniversary_01',
  'ship_tairyo_bata_01', 'flag_sevastopol_01', 'flag_york_city',
]);

function hasSkinSource(decor: DecorShopView | undefined, unit: string): boolean {
  // A shared skin source can have priced siblings but no wpcost vehicle of its own.
  for (const item of decor?.all?.() ?? []) {
    if (item.kind === 'skin' && item.key.startsWith(`${unit}/`)) return true;
  }
  return false;
}

type Grant = { error: string } | { effectiveResKey: string; targetUnlock: string };

export function validateGrant(
  kind: string, id: string, resourceKey: string,
  decor: DecorShopView | undefined, unlocks: UnlockShopView | undefined,
  vehicles: ReadonlyMap<string, string>,
): Grant {
  if (RESOURCE_KINDS.includes(kind)) {
    const key = resourceKey || id;
    if (!key || (id && id !== key)) return { error: 'INVALID_RESOURCE' };
    const parts = key.split('/');
    if (parts.length !== (kind === 'skin' ? 2 : 1) || parts.some((part, index) =>
      !part.trim() || part === '.' || part === '..' || part.includes('\\') ||
      part === '__proto__' || part === 'constructor' || (part === 'prototype' && index === 0))) {
      return { error: 'INVALID_RESOURCE' };
    }
    // DecorShop only lists positive prices. Missing prices are normal for event and market items.
    if (!decor?.price?.(kind, key)) {
      if (RESOURCE_KINDS.some((other) => other !== kind && decor?.price?.(other, key))) {
        return { error: 'INVALID_RESOURCE_KIND' };
      }
      const unit = parts[0]!;
      if (kind === 'skin' && !vehicles.has(unit.toLowerCase()) && !hasSkinSource(decor, unit)) {
        return { error: 'UNKNOWN_UNIT' };
      }
    }
    return { effectiveResKey: key, targetUnlock: '' };
  }

  const types = UNLOCK_TYPES.get(kind);
  if (!types) return { error: 'INVALID_KIND' };
  // Ship flags send both a decorator key and a potentially different unlock id.
  const targetUnlock = id || resourceKey;
  if (!targetUnlock) return { error: 'INVALID_UNLOCK' };
  if (typeof unlocks?.typeOf !== 'function') return { error: 'UNLOCKS_NOT_READY' };
  const type = unlocks.typeOf(targetUnlock);
  if (!type) return { error: 'UNKNOWN_UNLOCK' };
  if (type === 'award' && !targetUnlock.startsWith('ship_flag_') && !LEGACY_FLAGS.has(targetUnlock)) {
    return { error: 'INVALID_UNLOCK_TYPE' };
  }
  if (!types.includes(type)) return { error: kind === 'title' ? 'INVALID_TITLE' : 'INVALID_UNLOCK_TYPE' };
  return { effectiveResKey: '', targetUnlock };
}
