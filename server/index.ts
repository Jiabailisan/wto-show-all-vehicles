/**
 * Show All Vehicles & Right-Click Obtain (`jiabailisan.show-all-vehicles`)
 *
 * - Client pack `config/shop.blk.patch.jsonc` removes visibility-hiding flags
 *   (`showOnlyWhenBought`, `hideFeature`, `reqFeature`, `showByPlatform`, `hideByPlatform`)
 *   and adds the 6 remaining playable non-shop vehicles without touching any price, gift,
 *   event, or squadron flags (normal buy flows stay 100% intact).
 * - In `onDatasetsLoaded`, restores `onlyShownWhenOwned = true` in server memory for every
 *   vehicle unhidden or added by `shop.blk.patch.jsonc`, so hidden/discontinued vehicles NEVER
 *   enter AI bot pools (`battle-ranks.ts`) while remaining visible & obtainable in the client.
 * - Registers matching RPC `wto_mod.show_all_vehicles.grant` to add any non-`__wto_ai` vehicle
 *   directly into the player's `hangar` block in their profile and persist immediately.
 * - Registers matching RPC `wto_mod.show_all_vehicles.grant_unlock` to grant cosmetics using the
 *   exact profile blocks checked by the game client & WT-Offline:
 *     - `skin`, `decal`, `attachable` -> `resourcesInfo/core/<key>` (matches `decor-purchase.ts`,
 *       avoiding bogus unlock entries or accidentally over-granting shared unlocks).
 *     - `title`, `pilot`, `frame`, `medal`, `flag`, `background` -> `unlocks/unlock` (`earned:b=yes`,
 *       matches `unlock-purchase.ts` & `player-card-rules.ts`).
 */
import { existsSync, readFileSync } from 'node:fs';
import { join } from 'node:path';

interface BlkBlockView {
  name: string;
  params: Array<{ name: string; value: unknown }>;
  blocks: BlkBlockView[];
}

interface CatalogueVehicleView {
  readonly name: string;
  onlyShownWhenOwned?: boolean;
}

interface PlayerProfilesView {
  update(userId: string, change: (profile: BlkBlockView) => void): BlkBlockView;
  updateWhen?(userId: string, change: (profile: BlkBlockView) => boolean): boolean;
}

interface UnlockShopView {
  typeOf?(id: string): string | undefined;
}

interface ResearchVehicleView {
  readonly name: string;
  readonly parts?: readonly string[];
}

interface ResearchRulesView {
  readonly techTree?: {
    vehicle(name: string): ResearchVehicleView | undefined;
  };
}

interface ModContextView {
  readonly modDir: string;
  readonly logger: {
    info(message: string): void;
    warn(message: string): void;
    error(message: string): void;
  };
  readonly hooks: {
    onDatasetsLoaded(handler: (datasets: {
      readonly vehicles?: CatalogueVehicleView[];
    }) => void | Promise<void>): void;
    onCataloguesReady(handler: (catalogues: {
      readonly profiles?: unknown;
      readonly research?: unknown;
      readonly unlocks?: unknown;
    }) => void | Promise<void>): void;
  };
  readonly routes: {
    readonly matching: {
      register(
        method: string,
        handler: (req: {
          readonly method: string;
          readonly params: Readonly<Record<string, unknown>>;
          readonly userId: string | undefined;
        }) => Record<string, unknown>,
      ): void;
    };
  };
}

const FORBIDDEN_IDS = new Set(['__proto__', 'constructor', 'prototype']);
const RESOURCE_ONLY_KINDS = new Set(['skin', 'decal', 'attachable']);

function isValidIdentifier(value: string, maxLen = 256): boolean {
  if (!value || value.length > maxLen) return false;
  if (FORBIDDEN_IDS.has(value)) return false;
  return /^[^\x00-\x1f\x7f]+$/.test(value);
}

function stripJsoncComments(input: string): string {
  let out = '';
  let inString = false;
  let escaped = false;
  for (let i = 0; i < input.length; i += 1) {
    const ch = input[i]!;
    const next = input[i + 1];
    if (inString) {
      out += ch;
      if (escaped) {
        escaped = false;
      } else if (ch === '\\') {
        escaped = true;
      } else if (ch === '"') {
        inString = false;
      }
      continue;
    }
    if (ch === '"') {
      inString = true;
      out += ch;
      continue;
    }
    if (ch === '/' && next === '/') {
      i += 2;
      while (i < input.length && input[i] !== '\n') i += 1;
      if (i < input.length) out += '\n';
      continue;
    }
    if (ch === '/' && next === '*') {
      i += 2;
      while (i < input.length && !(input[i] === '*' && input[i + 1] === '/')) {
        if (input[i] === '\n') out += '\n';
        i += 1;
      }
      i += 1;
      continue;
    }
    out += ch;
  }
  return out.replace(/,\s*([}\]])/g, '$1');
}

function loadUnhiddenVehicleIds(modDir: string, logger: ModContextView['logger']): Set<string> {
  // Only shield units that originally had `showOnlyWhenBought` (or were added by `addBlock`).
  // Shielding `reqFeature` / `hideFeature` / platform-filtered units would mark squadron, store,
  // and trophy vehicles as `onlyShownWhenOwned = true`, breaking normal research/buy/store flows.
  const ids = new Set<string>();
  const patchPath = join(modDir, 'client', 'packs', 'char.vromfs.bin', 'config', 'shop.blk.patch.jsonc');
  if (!existsSync(patchPath)) return ids;
  try {
    const parsed = JSON.parse(stripJsoncComments(readFileSync(patchPath, 'utf8'))) as {
      ops?: Array<{
        op?: string;
        path?: string[];
        name?: string;
        block?: { blocks?: Array<{ name?: string }> };
      }>;
    };
    for (const op of parsed.ops ?? []) {
      if (op.op === 'removeParam' && op.name === 'showOnlyWhenBought' && Array.isArray(op.path) && op.path.length > 0) {
        const last = op.path[op.path.length - 1] ?? '';
        const unitId = last.replace(/\[\d+\]$/, '').trim().toLowerCase();
        if (unitId) ids.add(unitId);
      } else if (op.op === 'addBlock' && typeof op.name === 'string') {
        const childBlocks = op.block?.blocks;
        if (Array.isArray(childBlocks) && childBlocks.length > 0) {
          for (const child of childBlocks) {
            const childId = typeof child?.name === 'string' ? child.name.trim().toLowerCase() : '';
            if (childId) ids.add(childId);
          }
        } else {
          const unitId = op.name.trim().toLowerCase();
          if (unitId) ids.add(unitId);
        }
      }
    }
  } catch (err) {
    logger.warn(`failed to parse shop.blk.patch.jsonc for AI pool shielding: ${String(err)}`);
  }
  return ids;
}

/** The profile's block with that name, created and appended when the profile has none yet. */
function ensureProfileBlock(profile: BlkBlockView, name: string): BlkBlockView {
  let block = profile.blocks.find((b) => b.name === name);
  if (!block) {
    block = { name, params: [], blocks: [] };
    profile.blocks.push(block);
  }
  return block;
}

function addOwnedVehicleToProfile(profile: BlkBlockView, unitName: string): boolean {
  const hangar = ensureProfileBlock(profile, 'hangar');
  if (hangar.blocks.some((b) => b.name === unitName)) {
    return false;
  }
  hangar.blocks.push({ name: unitName, params: [], blocks: [] });
  return true;
}

function addEarnedUnlockToProfile(profile: BlkBlockView, unlockId: string): boolean {
  const unlocks = ensureProfileBlock(profile, 'unlocks');
  const existing = unlocks.blocks.find(
    (b) => b.name === 'unlock' && b.params.some((p) => {
      const v = p.value as { type?: unknown; value?: unknown } | undefined;
      return p.name === 'item' && v?.type === 'string' && v.value === unlockId;
    }),
  );
  if (existing) {
    const alreadyEarned = existing.params.some((p) => {
      const v = p.value as { type?: unknown; value?: unknown } | undefined;
      return p.name === 'earned' && v?.type === 'bool' && v.value === true;
    });
    if (alreadyEarned) return false;
  }
  // Preserve existing stage/progress params in the sequential order the client expects:
  // item, cachedIndex, expired, earned, [stage], [progress].
  const stageParam = existing?.params.find((p) => {
    const v = p.value as { type?: unknown; value?: unknown } | undefined;
    return p.name === 'stage' && v?.type === 'int' && typeof v.value === 'number' && v.value > 0;
  });
  const progressParam = existing?.params.find((p) => {
    const v = p.value as { type?: unknown; value?: unknown } | undefined;
    return p.name === 'progress' && v?.type === 'int' && typeof v.value === 'number' && v.value > 0;
  });
  const earnedParams: Array<{ name: string; value: unknown }> = [
    { name: 'item', value: { type: 'string', value: unlockId } },
    { name: 'cachedIndex', value: { type: 'int', value: -1 } },
    { name: 'expired', value: { type: 'bool', value: false } },
    { name: 'earned', value: { type: 'bool', value: true } },
  ];
  if (stageParam) earnedParams.push(stageParam);
  if (progressParam) earnedParams.push(progressParam);
  if (existing) {
    existing.params = earnedParams;
    return true;
  }
  unlocks.blocks.push({ name: 'unlock', params: earnedParams, blocks: [] });
  return true;
}

function addResourceToProfile(profile: BlkBlockView, resourceKey: string): boolean {
  const core = ensureProfileBlock(ensureProfileBlock(profile, 'resourcesInfo'), 'core');
  if (core.blocks.some((b) => b.name === resourceKey)) {
    return false;
  }
  core.blocks.push({ name: resourceKey, params: [], blocks: [] });
  return true;
}

export default {
  setup(ctx: ModContextView): void {
    const unhiddenVehicleIds = loadUnhiddenVehicleIds(ctx.modDir, ctx.logger);
    /** Every unit name the server's catalogue has, lower-cased to the name it is spelled with. */
    const knownVehicles = new Map<string, string>();
    let profiles: PlayerProfilesView | undefined;
    let research: ResearchRulesView | undefined;
    let unlocks: UnlockShopView | undefined;

    ctx.hooks.onDatasetsLoaded((datasets) => {
      if (!Array.isArray(datasets.vehicles)) return;
      let shielded = 0;
      for (const v of datasets.vehicles) {
        const name = typeof v?.name === 'string' ? v.name : '';
        if (!name) continue;
        const id = name.toLowerCase();
        knownVehicles.set(id, name);
        if (!unhiddenVehicleIds.has(id)) continue;
        v.onlyShownWhenOwned = true;
        shielded++;
      }
      if (unhiddenVehicleIds.size > 0) {
        ctx.logger.info(`shielded ${shielded} unhidden/discontinued vehicles from AI bot pools`);
      }
    });

    ctx.hooks.onCataloguesReady((catalogues) => {
      const p = catalogues.profiles as Partial<PlayerProfilesView> | undefined;
      if (p && typeof p.update === 'function') {
        profiles = p as PlayerProfilesView;
      }
      research = catalogues.research as ResearchRulesView | undefined;
      unlocks = catalogues.unlocks as UnlockShopView | undefined;
      ctx.logger.info('Show & Obtain All Vehicles ready');
    });

    ctx.routes.matching.register('wto_mod.show_all_vehicles.grant', ({ userId, params }) => {
      if (!profiles) return { ok: false, error: 'PROFILES_NOT_READY' };
      if (!userId) return { ok: false, error: 'NO_USER' };

      const rawUnit = typeof params.unit === 'string' ? params.unit.trim() : '';
      if (!isValidIdentifier(rawUnit, 128) || /\s/.test(rawUnit) || rawUnit.toLowerCase().endsWith('__wto_ai')) {
        return { ok: false, error: 'INVALID_UNIT' };
      }

      const techVehicle = research?.techTree?.vehicle(rawUnit);
      // Only units the catalogue knows may be written: a stale or hand-made request must not
      // leave a hangar entry behind that no game file describes. The catalogue is read in
      // onDatasetsLoaded, before any matching route can be called.
      const canonicalName = techVehicle?.name ?? knownVehicles.get(rawUnit.toLowerCase());
      if (!canonicalName) return { ok: false, error: 'UNKNOWN_UNIT' };
      const parts = techVehicle?.parts ?? [];

      let added = false;
      const mutate = (profile: BlkBlockView): boolean => {
        if (addOwnedVehicleToProfile(profile, canonicalName)) added = true;
        for (const part of parts) {
          if (addOwnedVehicleToProfile(profile, part)) added = true;
        }
        return added;
      };
      if (typeof profiles.updateWhen === 'function') {
        profiles.updateWhen(userId, mutate);
      } else {
        profiles.update(userId, (profile) => { mutate(profile); });
      }

      ctx.logger.info(`grant vehicle "${canonicalName}" to user=${userId} (newlyAdded=${added})`);
      return { ok: true, unit: canonicalName, newlyAdded: added };
    });

    ctx.routes.matching.register('wto_mod.show_all_vehicles.grant_unlock', ({ userId, params }) => {
      if (!profiles) return { ok: false, error: 'PROFILES_NOT_READY' };
      if (!userId) return { ok: false, error: 'NO_USER' };

      const rawUnlockId = typeof params.id === 'string' ? params.id.trim() : '';
      const rawResourceKey = typeof params.resourceKey === 'string' ? params.resourceKey.trim() : '';
      const kind = typeof params.kind === 'string' ? params.kind.trim().toLowerCase() : '';

      const unlockId = isValidIdentifier(rawUnlockId) ? rawUnlockId : '';
      const resourceKey = isValidIdentifier(rawResourceKey) ? rawResourceKey : '';
      if (!unlockId && !resourceKey) {
        return { ok: false, error: 'INVALID_UNLOCK' };
      }

      const isResourceOnly = RESOURCE_ONLY_KINDS.has(kind);
      const effectiveResKey = isResourceOnly ? (resourceKey || unlockId) : '';
      const targetUnlock = !isResourceOnly ? (unlockId || resourceKey) : '';

      if (!isResourceOnly && targetUnlock && typeof unlocks?.typeOf === 'function') {
        const knownType = unlocks.typeOf(targetUnlock);
        if (knownType === undefined) {
          return { ok: false, error: 'UNKNOWN_UNLOCK' };
        }
        if (kind === 'title' && knownType !== 'title') {
          return { ok: false, error: 'INVALID_TITLE' };
        }
      }

      let newlyAdded = false;
      const mutate = (profile: BlkBlockView): boolean => {
        if (isResourceOnly) {
          if (effectiveResKey && addResourceToProfile(profile, effectiveResKey)) newlyAdded = true;
        } else if (targetUnlock && addEarnedUnlockToProfile(profile, targetUnlock)) {
          newlyAdded = true;
        }
        return newlyAdded;
      };
      if (typeof profiles.updateWhen === 'function') {
        profiles.updateWhen(userId, mutate);
      } else {
        profiles.update(userId, (profile) => { mutate(profile); });
      }

      ctx.logger.info(
        `grant unlock kind="${kind || 'generic'}" id="${targetUnlock || unlockId}" res="${effectiveResKey}" to user=${userId} (newlyAdded=${newlyAdded})`,
      );
      return { ok: true, id: targetUnlock || unlockId, resourceKey: effectiveResKey, kind, newlyAdded };
    });
  },
};
