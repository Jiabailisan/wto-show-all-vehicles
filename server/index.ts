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
 * - Registers matching RPC `wto_mod.show_all_vehicles.ace_crew` to max every crew skill
 *   (aircraft/helicopter, tank, ship, infantry) and set all trained vehicles to Ace (`spec:i=2`).
 *   The `profile.onRefresh` hook keeps trained vehicles Ace on fully maxed crews, so vehicles
 *   trained or swapped in later (for example a tank after an aircraft) also get Ace.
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

interface CrewSkillFactsView {
  readonly levelCosts?: readonly number[];
}

interface CrewSkillCatalogueView {
  skill?(page: string, skill: string): CrewSkillFactsView | undefined;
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
      readonly crew?: unknown;
    }) => void | Promise<void>): void;
    readonly profile: {
      onRefresh(handler: (profile: BlkBlockView, userId: string) => void): void;
    };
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

const CREW_MEMBER = 'crewMember_0';
const ACE_SPEC = 2;

// Every crew skill page, with the maximum skill level from 2.61's config/crew_skills.blk
// as a fallback. The live CrewSkillCatalogue overrides these maxima when available.
const CREW_SKILL_SLOTS: ReadonlyArray<{ readonly page: string; readonly skills: ReadonlyArray<{ readonly skill: string; readonly max: number }> }> = [
  { page: 'pilot', skills: [
    { skill: 'eyesight', max: 50 }, { skill: 'hearing', max: 50 },
    { skill: 'gForceTolerance', max: 100 }, { skill: 'endurance', max: 100 }, { skill: 'vitality', max: 100 },
  ] },
  { page: 'gunner', skills: [
    { skill: 'members', max: 10 }, { skill: 'accuracy', max: 50 }, { skill: 'density', max: 50 },
    { skill: 'gForceTolerance', max: 100 }, { skill: 'endurance', max: 100 }, { skill: 'vitality', max: 100 },
  ] },
  { page: 'driver', skills: [
    { skill: 'eyesight', max: 100 }, { skill: 'field_repair', max: 50 }, { skill: 'machine_gunner', max: 50 },
    { skill: 'vitality', max: 100 }, { skill: 'driving', max: 50 },
  ] },
  { page: 'tank_gunner', skills: [
    { skill: 'eyesight', max: 100 }, { skill: 'field_repair', max: 50 }, { skill: 'machine_gunner', max: 50 },
    { skill: 'vitality', max: 100 }, { skill: 'tracking', max: 50 }, { skill: 'distance_estimation', max: 50 },
  ] },
  { page: 'commander', skills: [
    { skill: 'eyesight', max: 100 }, { skill: 'field_repair', max: 50 }, { skill: 'machine_gunner', max: 50 },
    { skill: 'vitality', max: 100 }, { skill: 'leadership', max: 50 },
  ] },
  { page: 'loader', skills: [
    { skill: 'eyesight', max: 100 }, { skill: 'field_repair', max: 50 }, { skill: 'machine_gunner', max: 50 },
    { skill: 'vitality', max: 100 }, { skill: 'loading_time_mult', max: 50 },
  ] },
  { page: 'radio_gunner', skills: [
    { skill: 'eyesight', max: 100 }, { skill: 'field_repair', max: 50 }, { skill: 'machine_gunner', max: 50 },
    { skill: 'vitality', max: 100 }, { skill: 'machine_gun_accuracy', max: 50 },
    { skill: 'machine_gun_reloading', max: 50 }, { skill: 'radio_distance', max: 50 },
  ] },
  { page: 'ship_commander', skills: [
    { skill: 'leadership', max: 50 }, { skill: 'interchangeability', max: 50 }, { skill: 'radio_distance', max: 50 },
  ] },
  { page: 'ship_look_out_station', skills: [
    { skill: 'air_spotting', max: 50 }, { skill: 'ground_spotting', max: 50 }, { skill: 'torpedo_spotting', max: 50 },
  ] },
  { page: 'ship_engine_room', skills: [
    { skill: 'operation_time_mult', max: 50 }, { skill: 'antifire_skill_mult', max: 100 },
  ] },
  { page: 'ship_artillery', skills: [
    { skill: 'main_caliber_loading_time', max: 50 }, { skill: 'aux_caliber_loading_time', max: 100 },
    { skill: 'antiair_caliber_loading_time', max: 100 }, { skill: 'anti_air_gunner_max_angle', max: 100 },
    { skill: 'aux_gunner_max_angle', max: 100 }, { skill: 'dist_fuse_penalty', max: 50 },
  ] },
  { page: 'ship_damage_control', skills: [
    { skill: 'unwatering', max: 100 }, { skill: 'extinguish_time', max: 50 },
    { skill: 'repair_time', max: 50 }, { skill: 'survive_effort_mult', max: 100 },
  ] },
  { page: 'vitality', skills: [
    { skill: 'hpMult', max: 50 }, { skill: 'enduranceMult', max: 50 },
    { skill: 'longerBreathHolding', max: 50 }, { skill: 'medkitHealingPowerMult', max: 50 },
  ] },
  { page: 'vision', skills: [
    { skill: 'visionSpottingDistanceMultiplier', max: 50 }, { skill: 'visionSpottingMultiplier', max: 50 },
  ] },
  { page: 'mobility', skills: [
    { skill: 'runSpeedMult', max: 50 }, { skill: 'aimSpeedMult', max: 50 },
    { skill: 'bombPlantSpeedMult', max: 50 }, { skill: 'weaponChangeSpeedMult', max: 50 }, { skill: 'poseChangeSpeedMult', max: 50 },
  ] },
  { page: 'weapon_handling', skills: [
    { skill: 'reloadSpeedMult', max: 50 }, { skill: 'horizontalRecoilMult', max: 50 },
    { skill: 'verticalRecoilMult', max: 50 }, { skill: 'weaponTurningSpeedMult', max: 50 }, { skill: 'weaponSwayForceMult', max: 50 },
  ] },
  { page: 'groundService', skills: [
    { skill: 'repair', max: 50 }, { skill: 'repairRank', max: 5 }, { skill: 'airReloadSkill', max: 50 },
    { skill: 'heal', max: 100 }, { skill: 'squadAdditionalSoldierCount', max: 2 },
  ] },
];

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

function setProfileParam(block: BlkBlockView, name: string, value: unknown): void {
  const existing = block.params.find((p) => p.name === name);
  if (existing) existing.value = value;
  else block.params.push({ name, value });
}

function crewSkillMax(catalogue: CrewSkillCatalogueView | undefined, page: string, skill: string, fallback: number): number {
  const facts = catalogue?.skill?.(page, skill);
  const max = facts?.levelCosts?.length ?? 0;
  return Number.isInteger(max) && max > 0 ? max : fallback;
}

function crewSkillsMaxed(crew: BlkBlockView, catalogue: CrewSkillCatalogueView | undefined): boolean {
  for (const slot of CREW_SKILL_SLOTS) {
    const page = crew.blocks.find((b) => b.name === slot.page);
    const member = page?.blocks.find((b) => b.name === CREW_MEMBER);
    if (!member) return false;
    for (const entry of slot.skills) {
      const max = crewSkillMax(catalogue, slot.page, entry.skill, entry.max);
      const value = member.params.find((p) => p.name === entry.skill)?.value as { type?: unknown; value?: unknown } | undefined;
      const current = value?.type === 'int64' || value?.type === 'int' ? Number(value.value) : NaN;
      if (!Number.isFinite(current) || current < max) return false;
    }
  }
  return true;
}

function setTrainedVehiclesAce(crew: BlkBlockView): number {
  const vehicles = crew.blocks.find((b) => b.name === 'aircrafts');
  if (!vehicles) return 0;

  const pairs: Array<{ vehicle: string; spec: number }> = [];
  let pendingVehicle: string | null = null;
  for (const param of vehicles.params) {
    const v = param.value as { type?: unknown; value?: unknown } | undefined;
    if (param.name === 'trained' && v?.type === 'string' && typeof v.value === 'string') {
      if (pendingVehicle !== null) pairs.push({ vehicle: pendingVehicle, spec: 0 });
      pendingVehicle = v.value;
    } else if (param.name === 'spec' && pendingVehicle !== null) {
      pairs.push({ vehicle: pendingVehicle, spec: v?.type === 'int' && typeof v.value === 'number' ? v.value : 0 });
      pendingVehicle = null;
    }
  }
  if (pendingVehicle !== null) pairs.push({ vehicle: pendingVehicle, spec: 0 });
  if (pairs.length === 0) return 0;

  let specsChanged = 0;
  for (const pair of pairs) if (pair.spec !== ACE_SPEC) specsChanged += 1;
  const hasProgress = crew.blocks.some((b) => b.name === 'expertToAceProgress');
  if (specsChanged === 0 && !hasProgress) return 0;

  const rest = vehicles.params.filter((p) => p.name !== 'trained' && p.name !== 'spec');
  vehicles.params = [
    ...pairs.flatMap((pair) => [
      { name: 'trained', value: { type: 'string', value: pair.vehicle } },
      { name: 'spec', value: { type: 'int', value: ACE_SPEC } },
    ]),
    ...rest,
  ];
  // All trained vehicles are Ace now, so the old Expert-to-Ace RP progress is obsolete.
  crew.blocks = crew.blocks.filter((b) => b.name !== 'expertToAceProgress');
  return specsChanged;
}

function upgradeCrewToAce(
  profile: BlkBlockView,
  crewId: number,
  catalogue: CrewSkillCatalogueView | undefined,
): { skillsChanged: number; specsChanged: number } | undefined {
  const crews = profile.blocks.find((b) => b.name === 'crews');
  const crew = crews?.blocks.find((b) => b.name === `c${crewId}`);
  if (!crew) return undefined;

  let skillsChanged = 0;
  for (const slot of CREW_SKILL_SLOTS) {
    const page = ensureProfileBlock(crew, slot.page);
    const member = ensureProfileBlock(page, CREW_MEMBER);
    for (const entry of slot.skills) {
      const max = crewSkillMax(catalogue, slot.page, entry.skill, entry.max);
      const existing = member.params.find((p) => p.name === entry.skill);
      const value = existing?.value as { type?: unknown; value?: unknown } | undefined;
      const current = value?.type === 'int64' || value?.type === 'int' ? Number(value.value) : NaN;
      if (current === max && value?.type === 'int64') continue;
      setProfileParam(member, entry.skill, { type: 'int64', value: BigInt(max) });
      skillsChanged += 1;
    }
  }

  const specsChanged = setTrainedVehiclesAce(crew);
  return { skillsChanged, specsChanged };
}

export default {
  setup(ctx: ModContextView): void {
    const unhiddenVehicleIds = loadUnhiddenVehicleIds(ctx.modDir, ctx.logger);
    /** Every unit name the server's catalogue has, lower-cased to the name it is spelled with. */
    const knownVehicles = new Map<string, string>();
    let profiles: PlayerProfilesView | undefined;
    let research: ResearchRulesView | undefined;
    let unlocks: UnlockShopView | undefined;
    let crewCatalogue: CrewSkillCatalogueView | undefined;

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
      const crew = catalogues.crew as Partial<CrewSkillCatalogueView> | undefined;
      if (crew && typeof crew.skill === 'function') crewCatalogue = crew as CrewSkillCatalogueView;
      ctx.logger.info('Show & Obtain All Vehicles ready');
    });

    // A one-click crew keeps its Ace status after normal hangar/lineup changes: WT-Offline's
    // train actions append a new `trained` entry without `spec`, which would leave a freshly
    // trained tank/ship/aircraft on a maxed crew at Basic qualification. Re-assert Ace on every
    // profile refresh (before updates are saved and returned to the client) for fully maxed crews.
    ctx.hooks.profile.onRefresh((profile, userId) => {
      const crews = profile.blocks.find((b) => b.name === 'crews');
      if (!crews) return;
      let specsChanged = 0;
      for (const crew of crews.blocks) {
        if (!crewSkillsMaxed(crew, crewCatalogue)) continue;
        specsChanged += setTrainedVehiclesAce(crew);
      }
      if (specsChanged > 0) {
        ctx.logger.info(`kept ${specsChanged} vehicle(s) on maxed crews at Ace qualification (user=${userId})`);
      }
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

    ctx.routes.matching.register('wto_mod.show_all_vehicles.ace_crew', ({ userId, params }) => {
      if (!profiles) return { ok: false, error: 'PROFILES_NOT_READY' };
      if (!userId) return { ok: false, error: 'NO_USER' };

      const rawCrewId = params.crewId;
      const crewId = typeof rawCrewId === 'number'
        ? rawCrewId
        : typeof rawCrewId === 'string' && /^\d+$/.test(rawCrewId.trim()) ? Number(rawCrewId.trim()) : Number.NaN;
      if (!Number.isInteger(crewId) || crewId < 0 || crewId > 999) {
        return { ok: false, error: 'INVALID_CREW' };
      }

      let outcome: { skillsChanged: number; specsChanged: number } | undefined;
      const mutate = (profile: BlkBlockView): boolean => {
        outcome = upgradeCrewToAce(profile, crewId, crewCatalogue);
        return outcome !== undefined;
      };
      if (typeof profiles.updateWhen === 'function') {
        profiles.updateWhen(userId, mutate);
      } else {
        profiles.update(userId, (profile) => { mutate(profile); });
      }
      if (!outcome) return { ok: false, error: 'CREW_NOT_FOUND' };

      ctx.logger.info(
        `made crew c${crewId} ace for user=${userId} (skillsChanged=${outcome.skillsChanged}, specsChanged=${outcome.specsChanged})`,
      );
      return {
        ok: true,
        crewId,
        skillsChanged: outcome.skillsChanged,
        specsChanged: outcome.specsChanged,
      };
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
