/**
 * Show All Vehicles & Right-Click Obtain (`jiabailisan.show-all-vehicles`)
 *
 * - Client pack `config/shop.blk.patch.jsonc` removes visibility-hiding flags
 *   (`showOnlyWhenBought`, `hideFeature`, `reqFeature`, `showByPlatform`, `hideByPlatform`)
 *   without touching any price, gift, event, or squadron flags (normal buy flows stay 100% intact).
 * - In `onDatasetsLoaded`, restores `onlyShownWhenOwned = true` in server memory for every
 *   vehicle unhidden by `shop.blk.patch.jsonc`, so hidden/discontinued vehicles NEVER enter
 *   AI bot pools (`battle-ranks.ts`) while remaining visible & obtainable in the client tech tree.
 * - Registers matching RPC `wto_mod.show_all_vehicles.grant` to add any non-`__wto_ai` vehicle
 *   directly into the player's `hangar` block in their profile and persist immediately.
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

function loadUnhiddenVehicleIds(modDir: string): Set<string> {
  const ids = new Set<string>([
    'po_2op_event',
    'ussr_t_72b3_2017_race',
    'germ_sturmmorser_sturmtiger_event',
    'md_460_usa',
    'us_amx_13_75',
    'us_amx_13_90',
  ]);
  const patchPath = join(modDir, 'client', 'packs', 'char.vromfs.bin', 'config', 'shop.blk.patch.jsonc');
  if (!existsSync(patchPath)) return ids;
  try {
    const parsed = JSON.parse(readFileSync(patchPath, 'utf8')) as {
      ops?: Array<{ op?: string; path?: string[]; name?: string }>;
    };
    for (const op of parsed.ops ?? []) {
      if (op.op !== 'removeParam' || !Array.isArray(op.path) || op.path.length === 0) continue;
      const last = op.path[op.path.length - 1] ?? '';
      const unitId = last.replace(/\[\d+\]$/, '').trim().toLowerCase();
      if (unitId) ids.add(unitId);
    }
  } catch {
    // Ignore malformed patch file
  }
  return ids;
}

function addOwnedVehicleToProfile(profile: BlkBlockView, unitName: string): boolean {
  let hangar = profile.blocks.find((b) => b.name === 'hangar');
  if (!hangar) {
    hangar = { name: 'hangar', params: [], blocks: [] };
    profile.blocks.push(hangar);
  }
  if (hangar.blocks.some((b) => b.name === unitName)) {
    return false;
  }
  hangar.blocks.push({ name: unitName, params: [], blocks: [] });
  return true;
}

function addEarnedUnlockToProfile(profile: BlkBlockView, unlockId: string): boolean {
  let unlocks = profile.blocks.find((b) => b.name === 'unlocks');
  if (!unlocks) {
    unlocks = { name: 'unlocks', params: [], blocks: [] };
    profile.blocks.push(unlocks);
  }
  const existing = unlocks.blocks.find(
    (b) => b.name === 'unlock' && b.params.some((p) => p.name === 'item' && (p.value as { value?: unknown })?.value === unlockId),
  );
  const earnedParams = [
    { name: 'item', value: { type: 'string', value: unlockId } },
    { name: 'cachedIndex', value: { type: 'int', value: -1 } },
    { name: 'expired', value: { type: 'bool', value: false } },
    { name: 'earned', value: { type: 'bool', value: true } },
  ];
  if (existing) {
    const alreadyEarned = existing.params.some(
      (p) => p.name === 'earned' && (p.value as { value?: unknown })?.value === true,
    );
    existing.params = earnedParams;
    return !alreadyEarned;
  }
  unlocks.blocks.push({ name: 'unlock', params: earnedParams, blocks: [] });
  return true;
}

function addResourceToProfile(profile: BlkBlockView, resourceKey: string): boolean {
  let resources = profile.blocks.find((b) => b.name === 'resourcesInfo');
  if (!resources) {
    resources = { name: 'resourcesInfo', params: [], blocks: [] };
    profile.blocks.push(resources);
  }
  let core = resources.blocks.find((b) => b.name === 'core');
  if (!core) {
    core = { name: 'core', params: [], blocks: [] };
    resources.blocks.push(core);
  }
  if (core.blocks.some((b) => b.name === resourceKey)) {
    return false;
  }
  core.blocks.push({ name: resourceKey, params: [], blocks: [] });
  return true;
}

export default {
  setup(ctx: ModContextView): void {
    const unhiddenVehicleIds = loadUnhiddenVehicleIds(ctx.modDir);
    let profiles: PlayerProfilesView | undefined;
    let research: ResearchRulesView | undefined;

    ctx.hooks.onDatasetsLoaded((datasets) => {
      if (!Array.isArray(datasets.vehicles) || unhiddenVehicleIds.size === 0) return;
      let shielded = 0;
      for (const v of datasets.vehicles) {
        if (unhiddenVehicleIds.has(v.name.toLowerCase())) {
          v.onlyShownWhenOwned = true;
          shielded++;
        }
      }
      ctx.logger.info(`shielded ${shielded} unhidden/discontinued vehicles from AI bot pools`);
    });

    ctx.hooks.onCataloguesReady((catalogues) => {
      const p = catalogues.profiles as Partial<PlayerProfilesView> | undefined;
      if (p && typeof p.update === 'function') {
        profiles = p as PlayerProfilesView;
      }
      research = catalogues.research as ResearchRulesView | undefined;
      ctx.logger.info('Show & Obtain All Vehicles ready');
    });

    ctx.routes.matching.register('wto_mod.show_all_vehicles.grant', ({ userId, params }) => {
      if (!profiles) return { ok: false, error: 'PROFILES_NOT_READY' };
      if (!userId) return { ok: false, error: 'NO_USER' };

      const rawUnit = typeof params.unit === 'string' ? params.unit.trim() : '';
      if (!rawUnit || rawUnit.toLowerCase().endsWith('__wto_ai')) {
        return { ok: false, error: 'INVALID_UNIT' };
      }

      const techVehicle = research?.techTree?.vehicle(rawUnit);
      const canonicalName = techVehicle?.name ?? rawUnit;
      const parts = techVehicle?.parts ?? [];

      let added = false;
      profiles.update(userId, (profile) => {
        if (addOwnedVehicleToProfile(profile, canonicalName)) added = true;
        for (const part of parts) {
          addOwnedVehicleToProfile(profile, part);
        }
      });

      ctx.logger.info(`grant vehicle "${canonicalName}" to user=${userId} (newlyAdded=${added})`);
      return { ok: true, unit: canonicalName, newlyAdded: added };
    });

    ctx.routes.matching.register('wto_mod.show_all_vehicles.grant_unlock', ({ userId, params }) => {
      if (!profiles) return { ok: false, error: 'PROFILES_NOT_READY' };
      if (!userId) return { ok: false, error: 'NO_USER' };

      const unlockId = typeof params.id === 'string' ? params.id.trim() : '';
      const resourceKey = typeof params.resourceKey === 'string' ? params.resourceKey.trim() : '';
      const kind = typeof params.kind === 'string' ? params.kind.trim().toLowerCase() : '';
      if (!unlockId && !resourceKey) {
        return { ok: false, error: 'INVALID_UNLOCK' };
      }

      const isResourceKind = kind === 'skin' || kind === 'decal' || kind === 'attachable';
      const effectiveResKey = resourceKey || (isResourceKind ? unlockId : '');
      let newlyAdded = false;

      profiles.update(userId, (profile) => {
        if (unlockId && addEarnedUnlockToProfile(profile, unlockId)) newlyAdded = true;
        if (effectiveResKey && addResourceToProfile(profile, effectiveResKey)) newlyAdded = true;
      });

      ctx.logger.info(
        `grant unlock kind="${kind || 'generic'}" id="${unlockId}" res="${effectiveResKey}" to user=${userId} (newlyAdded=${newlyAdded})`,
      );
      return { ok: true, id: unlockId, resourceKey: effectiveResKey, kind, newlyAdded };
    });
  },
};
