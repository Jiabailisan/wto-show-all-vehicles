import assert from 'node:assert/strict';
import test from 'node:test';
import mod from '../server/index.ts';

function fixture(types = {}) {
  const profile = { name: 'root', params: [], blocks: [] };
  const calls = [];
  let grant;
  mod.setup({
    modDir: import.meta.dirname, logger: { info() {}, warn() {} },
    hooks: {
      onDatasetsLoaded(fn) { fn({ vehicles: [{ name: 'm22' }] }); },
      onCataloguesReady(fn) {
        fn({
          profiles: {
            update() { assert.fail('expected conditional update'); },
            updateWhen(user, mutate) { calls.push(user); return mutate(profile) ? profile : undefined; },
          },
          decor: { all: () => [{ kind: 'skin', key: 'shared/camo' }], price(kind, key) {
            if (kind === 'skin' && key === 'shared/camo') return {};
            if (kind === 'attachable' && key === 'skull') return {};
          } },
          unlocks: types && { typeOf: id => new Map(Object.entries(types)).get(id) },
        });
      },
      profile: { onRefresh() {} },
    },
    routes: { matching: { register(method, handler) {
      if (method === 'wto_mod.show_all_vehicles.grant_unlock') {
        grant = params => handler({ userId: 'player', params });
      }
    } } },
  });
  return { grant, profile, calls };
}

test('paid, shared-source and non-sale cosmetics only create core resource keys once', () => {
  const { grant, profile } = fixture();
  const items = [['skin', 'shared/camo'], ['skin', 'shared/event'], ['skin', 'm22/event skin'], ['skin', 'm22/prototype'], ['decal', 'event-star'],
    ['attachable', 'skull'], ['attachable', 'market_charm']];
  for (const [kind, id] of items) {
    assert.equal(grant({ kind, id, resourceKey: id }).newlyAdded, true);
    assert.equal(grant({ kind, id }).newlyAdded, false);
  }
  assert.deepEqual(profile.blocks.map(b => b.name), ['resourcesInfo']);
  const [core] = profile.blocks[0].blocks;
  assert.equal(core.name, 'core');
  assert.deepEqual(core.blocks.map(b => b.name), items.map(([, id]) => id));
});

test('bad keys, wrong kinds and non-cosmetic unlocks never open a profile update', () => {
  const { grant, calls } = fixture({ quest: 'challenge', hero: 'title', loading_screen: 'award' });
  for (const params of [
    { kind: 'skin', id: 'missing/camo' }, { kind: 'skin', id: 'm22/' },
    { kind: 'skin', id: 'm22/..' }, { kind: 'skin', id: 'm22/a/b' },
    { kind: 'decal', id: 'm22/event' }, { kind: 'decal', id: 'skull' },
    { kind: 'attachable', id: 'constructor' }, { kind: 'decal', id: 'a', resourceKey: 'b' },
    { kind: 'decal', id: 'a', resourceKey: 'a\0' }, { kind: 'decal', id: 5 },
    { id: 'hero' }, { kind: 'other', id: 'hero' }, { kind: 'pilot', id: 'hero' },
    { kind: 'flag', id: 'loading_screen' }, { kind: 'medal', id: 'quest' }, { kind: 'title', id: 'unknown' },
  ]) assert.equal(grant(params).ok, false, JSON.stringify(params));
  assert.deepEqual(calls, []);
  assert.equal(fixture(null).grant({ kind: 'title', id: 'hero' }).error, 'UNLOCKS_NOT_READY');
});

test('ship flag writes its unlock id, not the decorator key; profile items are earned once', () => {
  const types = { ship_flag_germany_01: 'award', ship_tairyo_bata_01: 'award', hero: 'title', icon: 'pilot', border: 'frame', award: 'medal' };
  const { grant, profile } = fixture(types);
  for (const [id, type] of Object.entries(types)) {
    const params = type === 'award' ? { kind: 'flag', id, resourceKey: 'ship_decor' } : { kind: type, id };
    assert.equal(grant(params).newlyAdded, true);
    assert.equal(grant(params).newlyAdded, false);
  }
  assert.deepEqual(profile.blocks.map(b => b.name), ['unlocks']);
  assert.deepEqual(profile.blocks[0].blocks.map(b => b.params[0].value.value), Object.keys(types));
});

test("unconfirmed saves never report success for vehicles or cosmetics", () => {
  const handlers = {};
  let mode;
  mod.setup({
    modDir: import.meta.dirname, logger: { info() {}, warn() {} },
    hooks: {
      onDatasetsLoaded: fn => fn({vehicles: [{ name: "m22" }]}),
      onCataloguesReady: fn => fn({profiles: {
        update() { throw new Error("simulated save error"); },
        updateWhen(_, mutate) {
          if (mode === "throw") throw new Error("simulated save error");
          if (mode === "discard") mutate({params: [], blocks: []});
          return undefined;
        },
      }}),
      profile: { onRefresh() {} },
    },
    routes: { matching: { register: (id, fn) => { handlers[id.split(".").pop()] = fn; } } },
  });
  for (mode of ["throw", "discard", "skip"]) {
    assert.equal(handlers.grant({ userId: "1", params: { unit: "m22" } }).error, "PROFILE_NOT_SAVED");
    assert.equal(handlers.grant_unlock({ userId: "1", params: { kind: "skin", id: "m22/event" } }).error, "PROFILE_NOT_SAVED");
  }
});
