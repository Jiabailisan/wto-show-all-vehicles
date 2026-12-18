import assert from 'node:assert/strict';
import test from 'node:test';
import mod from '../server/index.ts';

const block = (name, ...blocks) => ({ name, blocks, params: [] });
const crew = id => block(`c${id}`, block('aircrafts'));
const profile = (...crews) => block('profile', block('crews', ...crews));
const train = (c, unit) => c.blocks[0].params.push({ name: 'trained', value: { type: 'string', value: unit } });
const specs = c => c.blocks[0].params.filter(p => p.name === 'spec').map(p => p.value.value);

function setup(player, saves = new Map(), options = {}) {
  let ready, refresh, rpc, query;
  mod.setup({
    modDir: import.meta.dirname,
    logger: { info() {}, warn() {}, error() {} },
    storage: { forPlayer: id => ({
      read: () => options.readUnavailable ? undefined : structuredClone(saves.get(id)),
      write(data) {
        if (options.failWrite) throw new Error('write failed');
        saves.set(id, structuredClone(data));
      },
    }) },
    hooks: {
      onDatasetsLoaded() {},
      onCataloguesReady(fn) { ready = fn; },
      profile: { onRefresh(fn) { refresh = fn; } },
    },
    routes: { matching: { register(method, fn) {
      if (method === 'wto_mod.show_all_vehicles.ace_crew') rpc = fn;
      if (method === 'wto_mod.show_all_vehicles.get_crew_status') query = fn;
    } } },
  });
  ready({ profiles: {
    update(id, change) { change(player); return player; },
    updateWhen(id, change) {
      if (options.throwSave) throw new Error('profile failed');
      const target = options.failSave ? structuredClone(player) : player;
      if (!change(target) || options.failSave) return undefined;
      refresh(target, id);
      return target;
    },
  } });
  const status = (crewId, userId = 'A') => query({ userId, params: { crewId } });
  return { refresh, click: params => rpc({ userId: 'A', params }), status, saves };
}

test('unavailable known storage never overwrites other crews or claims successful cancellation', () => {
  const options = {};
  const { click, status, saves } = setup(profile(crew(0), crew(1)), new Map(), options);
  assert.ok(click({ crewId: 0 }).ok);
  const prior = structuredClone(saves.get('A'));
  options.readUnavailable = true;
  assert.equal(click({ crewId: 1 }).error, 'ACE_STORAGE_UNAVAILABLE');
  assert.equal(click({ crewId: 0, maintain: false }).error, 'ACE_STORAGE_UNAVAILABLE');
  assert.deepEqual(saves.get('A'), prior);
  options.readUnavailable = false;
  assert.equal(status(0).maintaining, true);
  assert.equal(status(1).used, false);
});

test('only explicitly selected crews receive future Ace, even after restart', () => {
  const c = crew(0);
  train(c, 'plane');
  const player = profile(c);
  const saves = new Map([['A', { unrelated: 42 }]]);
  const result = setup(player, saves).click({ crewId: '0' });
  assert.equal(result.maintaining, true);
  assert.ok(result.skillsChanged > 0);
  assert.deepEqual(specs(c), [2]);
  assert.deepEqual(saves.get('A'), { unrelated: 42, aceCrews: ['c0'], aceCrewsOff: [] });
  // Identical max skills, but no selection for the second crew or other account.
  train(c, 'tank');
  c.blocks.push(block('expertToAceProgress'));
  const natural = structuredClone(c);
  natural.name = 'c1';
  player.blocks[0].blocks.push(natural);
  const before = structuredClone(player);
  const { refresh } = setup(player, saves);
  refresh(player, 'B');
  assert.deepEqual(player, before);
  refresh(player, 'A');
  assert.deepEqual(specs(c), [2, 2]);
  assert.deepEqual(natural, before.blocks[0].blocks[1]);
});

test('cancel stops future upgrades without refreshing or downgrading existing vehicles', () => {
  const a = crew(1), b = crew(2);
  train(a, 'plane');
  const player = profile(a, b);
  const { click, refresh, saves } = setup(player);
  click({ crewId: 1 });
  click({ crewId: 2, maintain: true });
  train(a, 'tank');
  train(b, 'ship');
  const before = structuredClone(player);
  assert.equal(click({ crewId: 1, maintain: false }).maintaining, false);
  assert.deepEqual(player, before);
  assert.deepEqual(saves.get('A').aceCrews, ['c2']);
  refresh(player, 'A');
  assert.deepEqual(specs(a), [2]);
  assert.deepEqual(specs(b), [2]);
});

test('missing crew, invalid parameters and failed profile saves never opt in', () => {
  const { click, saves } = setup(profile(crew(0)), new Map(), { failSave: true });
  assert.equal(click({ crewId: 3 }).error, 'CREW_NOT_FOUND');
  assert.equal(click({ crewId: 0, maintain: 'false' }).error, 'INVALID_MAINTAIN');
  assert.equal(click({ crewId: 0 }).error, 'PROFILE_NOT_SAVED');
  assert.equal(saves.size, 0);
});

test('failed or malformed storage does not activate automatic upgrades', () => {
  const c = crew(0), player = profile(c);
  const { click, refresh, saves } = setup(player, new Map(), { failWrite: true });
  const result = click({ crewId: 0 });
  assert.equal(result.error, 'ACE_STORAGE_WRITE_FAILED');
  assert.equal(result.profileUpdated, true);
  train(c, 'tank');
  refresh(player, 'A');
  assert.deepEqual(specs(c), []);
  saves.set('A', { aceCrews: 'c0' });
  refresh(player, 'A');
  assert.deepEqual(specs(c), []);
  assert.equal(click({ crewId: 0 }).error, 'ACE_STORAGE_UNAVAILABLE');
});

test('status is read-only; stopping an unused crew leaves no history', () => {
  const c = crew(0), player = profile(c);
  train(c, 'plane');
  const saves = new Map([['A', { aceCrews: ['c0'], unrelated: 7 }]]);
  const before = structuredClone({ player, saves });
  const { status, click } = setup(player, saves, { failWrite: true, throwSave: true });
  assert.deepEqual(status('0'), { ok: true, crewId: 0, used: true, maintaining: true });
  assert.deepEqual(status(0, 'B'), { ok: true, crewId: 0, used: false, maintaining: false });
  assert.deepEqual(click({ crewId: 1, maintain: false }), {
    ok: true, crewId: 1, used: false, maintaining: false, skillsChanged: 0, specsChanged: 0,
  });
  assert.equal(click({ crewId: 0, maintain: false }).error, 'ACE_STORAGE_WRITE_FAILED');
  assert.equal(status(0).maintaining, true);
  assert.deepEqual({ player, saves }, before);
});

test('legacy ON survives restart, transitions to OFF and can be reactivated', () => {
  const player = profile(crew(1));
  const saves = new Map([['A', { aceCrews: ['c1'], unrelated: 42 }]]);
  const off = { ok: true, crewId: 1, used: true, maintaining: false };
  const stopped = setup(player, saves).click({ crewId: 1, maintain: false });
  assert.deepEqual(stopped, { ...off, skillsChanged: 0, specsChanged: 0 });
  const { status, click } = setup(player, saves);
  assert.deepEqual(status(1), off);
  assert.equal(click({ crewId: 1, maintain: false }).used, true);
  const result = click({ crewId: 1 });
  assert.equal(result.used, true);
  assert.equal(result.maintaining, true);
  assert.deepEqual(setup(player, saves).status(1), { ...off, maintaining: true });
  assert.deepEqual(saves.get('A'), { unrelated: 42, aceCrews: ['c1'], aceCrewsOff: [] });
});

test('status and mutations fail cleanly on invalid input, malformed history and profile errors', () => {
  const { click, status, saves } = setup(profile(crew(0)), new Map(), { throwSave: true });
  assert.equal(status(0, '').error, 'NO_USER');
  for (const id of [undefined, null, 'c0', -1, 1000, 0.5, true]) {
    assert.equal(status(id).error, 'INVALID_CREW');
    assert.equal(click({ crewId: id }).error, 'INVALID_CREW');
  }
  assert.equal(click({ crewId: 0 }).error, 'PROFILE_NOT_SAVED');
  assert.equal(saves.size, 0);
  saves.set('A', { aceCrewsOff: ['c00'] });
  assert.equal(status(0).error, 'ACE_STORAGE_UNAVAILABLE');
  assert.equal(click({ crewId: 0 }).error, 'ACE_STORAGE_UNAVAILABLE');
});
