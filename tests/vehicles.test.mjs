import assert from "node:assert/strict";
import test from "node:test";
import { resolve } from "node:path";
import mod from "../server/index.ts";

const added = ["us_himag","ussr_aero_nkl_26","ussr_aero_nkl_26_42","su_22m4_iriaf","uk_battleship_king_georg_v","r_38_belgium","sw_aero_mr_vp"];
test("2.63 hidden vehicles: shield only intended AI entries, grant once and exclude clones", () => {
  const vehicles = [...added, "b-29_killstreak", "regular", "regular__wto_ai"].map(name => ({ name }));
  const profile = { blocks: [], params: [] };
  let grant;
  mod.setup({
    modDir: resolve(import.meta.dirname, ".."), logger: { info() {}, warn: assert.fail },
    hooks: {
      onDatasetsLoaded: fn => fn({ vehicles }),
      onCataloguesReady: fn => fn({ profiles: { update(_, change) { change(profile); return profile; } } }),
      profile: { onRefresh() {} },
    },
    routes: { matching: { register(method, fn) {
      if (method === "wto_mod.show_all_vehicles.grant") grant = unit => fn({ userId: "123", params: { unit } });
    } } },
  });
  for (const v of vehicles) assert.equal(!!v.onlyShownWhenOwned, !v.name.startsWith("regular"), v.name);
  assert.equal(grant("regular__wto_ai").error, "INVALID_UNIT");
  assert.equal(grant("missing").error, "UNKNOWN_UNIT");
  for (const name of added) {
    assert.equal(grant(name.toUpperCase()).newlyAdded, true);
    assert.equal(grant(name).newlyAdded, false);
  }
  assert.deepEqual(profile.blocks.find(b => b.name === "hangar").blocks.map(b => b.name), added);
});
