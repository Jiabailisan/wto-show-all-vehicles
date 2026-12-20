// Opt-in integration tests. Use the launcher stock backup, never the deployed packs.
import test from "node:test";
import assert from "node:assert/strict";
import { readFileSync, mkdtempSync, writeFileSync } from "node:fs";
import { join, resolve } from "node:path";
import { pathToFileURL } from "node:url";
import { execFileSync } from "node:child_process";

const { WTO_STOCK, WTO_SOURCE, WTO_SQ, WTO_TEST_OUTPUT } = process.env;
const rootDir = resolve(import.meta.dirname, "..");
const load = (name) => import(pathToFileURL(resolve(WTO_SOURCE, "packages", name + ".ts")).href);
const read = name => readFileSync(join(WTO_STOCK, name));
const endpoint = { host: "127.0.0.1", port: 1234 };

test("WT-Offline stock overlay", { skip: !WTO_STOCK || !WTO_SOURCE }, async t => {
  const { inspectModContent } = await load("mods/src/discovery");
  const { readModManifest } = await load("mods/src/manifest");
  const manifest = readModManifest(rootDir);
  assert.equal(manifest.id, "jiabailisan.show-all-vehicles");
  const mods = [{ rootDir, manifest, content: inspectModContent(rootDir, manifest) }];
  const { applyModPackOverlays } = await load("patcher/src/mods/pack-overlay");
  const { readArchive } = await load("vromfs/src/index");
  await t.test("no hidden flags or lost special vehicles", async () => {
    const { rebuildCharPack } = await load("patcher/src/char-pack");
    const { readPackBlk } = await load("patcher/src/pack-edit");
    const name = "char.vromfs.bin";
    const core = rebuildCharPack(read(name), endpoint, { placeholderDecals: false });
    const { pack } = applyModPackOverlays(core.pack, name, mods);
    const flags = new Set(["hideFeature", "showOnlyWhenBought", "reqFeature", "showByPlatform", "hideByPlatform",
      "showOnlyWhenResearch", "showOnlyWhenAvailableForPurchase"]);
    const remaining = [], names = new Set();
    function visit(block, path) {
      const indices = new Map();
      for (const child of block.blocks) {
        const i = indices.get(child.name) ?? 0;
        indices.set(child.name, i + 1);
        const next = [...path, child.name + (i ? `[${i}]` : "")];
        names.add(child.name);
        for (const { name } of child.params) {
          if (flags.has(name) && !child.name.endsWith("__wto_ai"))
            remaining.push({ op: "removeParam", path: next, name });
        }
        visit(child, next);
      }
    }
    visit(readPackBlk(pack, "config/shop.blk"), []);
    assert.deepEqual(remaining, [], JSON.stringify(remaining, null, 2));
    const economy = new Set(readPackBlk(pack, "config/wpcost.blk").blocks.map(b => b.name));
    for (const id of ["us_himag","ussr_aero_nkl_26","ussr_aero_nkl_26_42","su_22m4_iriaf","uk_battleship_king_georg_v","r_38_belgium","sw_aero_mr_vp"]) {
      if (economy.has(id)) assert.ok(names.has(id), id);
    }
    for (const op of JSON.parse(readFileSync(join(rootDir, "client/packs", name, "config/shop.blk.patch.jsonc"))).ops) {
      if (op.op !== "addBlock") continue;
      for (const b of [op, ...(op.block.blocks ?? [])]) assert.ok(names.has(b.name), b.name);
    }
  });
  await t.test("localization overlay", () => {
    const name = "lang.vromfs.bin";
    const { pack } = applyModPackOverlays(read(name), name, mods);
    const menu = readArchive(pack).files.get("lang/menu.csv");
    const menuText = Buffer.from(menu).toString();
    assert.ok(menuText.includes("周年纪念"));
    assert.ok(menuText.includes("1.97 维京狂怒"));
    assert.ok(menuText.includes("decals/group/winter_movie"));
    assert.ok(menuText.includes("title/title_2v2_master"));
    for (const [key, label] of [["aceCrew", "一键王牌"], ["aceOn", "一键王牌 维持ON"], ["aceOff", "一键王牌 维持OFF"]]) {
      const row = menuText.split("\n").find(s => s.includes(`wto/showAllVehicles/${key}\"`));
      assert.ok(row?.includes(label), key);
    }
  });
  await t.test("GUI patches after core and optional Quirrel syntax", async () => {
    const { rebuildGuiPack } = await load("patcher/src/gui-pack");
    const { applyModGuiPatches } = await load("patcher/src/mods/gui-overlay");
    const core = rebuildGuiPack(read("gui.vromfs.bin"), endpoint, join(WTO_SOURCE, "patches/gui"));
    assert.deepEqual(core.failures, []);
    const overlay = applyModPackOverlays(core.pack, "gui.vromfs.bin", mods);
    const result = applyModGuiPatches(overlay.pack, endpoint, mods);
    const before = readArchive(core.pack), after = readArchive(result.pack);
    const scripts = [...after.files].filter(([name, buf]) => name.endsWith(".nut") && (!before.files.has(name) || !Buffer.from(buf).equals(before.files.get(name))));
    t.diagnostic(`${result.applied.length} patches, ${scripts.length} changed scripts`);
    for (const [name, buf] of scripts) {
      const src = Buffer.from(buf).toString();
      const firstDeclaration = src.search(/^(?:let|const|local|class|function|enum)\s/m);
      if (firstDeclaration >= 0)
        assert.doesNotMatch(src.slice(firstDeclaration), /^(?:from|import)\s+"/m, `Late import: ${name}`);
    }
    if (WTO_SQ && WTO_TEST_OUTPUT) {
      const dir = mkdtempSync(join(WTO_TEST_OUTPUT, "syntax-"));
      for (const [index, [name, buf]] of scripts.entries()) {
        const file = join(dir, `${index}.nut`);
        writeFileSync(file, buf, { flag: "wx" });
        try { execFileSync(WTO_SQ, ["--syntax-check", file], { stdio: "pipe" }); }
        catch (e) { assert.fail(`${name}: ${e.stdout} ${e.stderr}`); }
      }
      if (process.env.WTO_PYTHON) {
        execFileSync(process.env.WTO_PYTHON, ["-B", join(import.meta.dirname, "compile_gui.py"),
          dir, ...scripts.map(([name]) => name)], { input: result.pack });
        t.diagnostic(`Bytecode compiled: ${scripts.length}`);
      }
    }
    const modernOnly = [
      "native-background-focus",
      "native-collection-member-tiles",
      "native-collection-members",
      "native-damage-empty",
      "native-damage-options",
      "native-damage-slots",
      "native-decal-favorite",
      "native-decal-search",
      "native-decal-selection",
      "native-decal-texture",
      "native-decor-groups",
      "native-identity-appearance",
      "native-identity-background",
      "native-identity-image-tiles",
      "native-identity-images",
      "native-identity-title-rows",
      "native-identity-titles",
      "native-medal-callback",
      "native-medal-selection",
      "native-profile-camo-actions",
      "native-profile-camos",
      "native-profile-decal-detail",
      "native-profile-decal-favorite",
      "native-profile-decal-hover",
      "native-profile-decals",
      "native-profile-medal-list",
      "native-profile-sheets",
      "native-sets-collection-list",
      "native-sets-collections",
      "native-sets-showcases",
      "native-skin-selection",
      "profile-avatars-picker",
      "profile-background-obtain",
      "profile-background-picker",
      "profile-decals-obtain-btn",
      "profile-medals-obtain-reactive",
    ];
    const absent = before.files.has("reactivegui/user/collectionspage.nut")
      ? []
      : modernOnly.map(patch => `jiabailisan-show-all-vehicles/${patch}`);
    assert.deepEqual(result.failures.filter(f => !absent.includes(f.patchId)), []);
    assert.ok(result.applied.length >= 29);
    assert.ok(after.files.has("scripts/jiabailisan/showallvehicles.nut"));
    if (before.files.has("reactivegui/user/collectionspage.nut")) {
      for (const file of ["catalogids", "catalogmeta", "catalogmodel", "cataloggroups", "catalogskins"])
        assert.ok(after.files.has(`scripts/jiabailisan/${file}.nut`));
      for (const file of after.files.keys())
        assert.doesNotMatch(file, /jiabailisan\/catalog\.(nut|tpl)$/);
      const source = name => Buffer.from(after.files.get(`scripts/${name}.nut`)).toString();
      assert.match(source("user/skins/skinspagepublisher"), /wtoMissing/);
      assert.ok(source("user/decals/decalspagepublisher").includes("missingSelection(page) == null"));
      assert.ok(source("customization/customizationwnd").includes("enabled = false"));
      assert.ok(source("user/profilehandler").includes("wtoPlaceholder"));
      assert.ok(source("customization/decoratortypeutils").includes("indexDecalTextures(index)"));
      assert.ok(source("jiabailisan/catalogskins").includes("dldata/downloadable_skins.blk"));
      for (const target of ["customization/customizationwnd", "user/skins/skinsview"])
        assert.ok(source(target).includes("eachMissingSkin("), target);
      assert.ok(source("collections/collectionspagepublisher").includes("placeholder = true"));
    }
    if (before.files.has("reactivegui/user/medalpage.nut")) {
      const medals = Buffer.from(after.files.get("reactivegui/user/medalpage.nut")).toString();
      const buttonMargin = id => medals.split(`id = "${id}"`)[1]?.split("}")[0].match(/margin\s*=\s*(\[[^\]]+\])/u)?.[1];
      const favoriteMargin = buttonMargin("checkbox_favorites");
      assert.ok(favoriteMargin, "Missing native medal tracking button margin");
      assert.equal(buttonMargin("btn_wto_obtain_medal"), favoriteMargin, "Medal buttons must align");
    }
    const crew = Buffer.from(after.files.get("scripts/crew/crewwndhandler.nut")).toString();
    for (const phrase of ["get_crew_status", "aceOn", "aceOff", "onWtoStopAceCrew", "ensureWtoAceCrewButton()"])
      assert.ok(crew.includes(phrase), phrase);
    const clients = scripts.filter(([, buf]) => Buffer.from(buf).includes("wtoObtain("));
    assert.ok(clients.length >= 9);
    for (const [name, buf] of clients) {
      if (!name.endsWith("/showallvehicles.nut")) assert.ok(Buffer.from(buf).includes("import wtoObtain"), name);
    }
  });
});
