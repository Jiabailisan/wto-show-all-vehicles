import assert from "node:assert/strict";
import { readFileSync, writeFileSync, mkdtempSync } from "node:fs";
import { join } from "node:path";
import { execFileSync } from "node:child_process";
import test from "node:test";

const { WTO_SQ, WTO_TEST_OUTPUT } = process.env;
const src = file => readFileSync(join(import.meta.dirname, "../client/packs/gui.vromfs.bin/scripts/jiabailisan", file + ".nut"), "utf8");
const ids = src("catalogids");
const groups = {};
let key;
for (const line of ids.split("\n")) {
  if (line.endsWith(" = [")) {
    key = line.trim().split(" ")[0];
    groups[key] = [];
  } else if (line.trim().startsWith('"')) groups[key].push(...JSON.parse(line).split("|"));
}
test("catalogue baseline preserves all 14 indexed ID spaces", () => {
  const lengths = { background:36, market:2024, skin:11757, downloaded:636, decal:4113, attachable:492, flag:263,
    damage:6, pilot:337, frame:73, medal:258, title:130, collection:41, showcase_type:10 };
  for (const [k, n] of Object.entries(lengths)) {
    assert.equal(groups[k].length, n, k);
    assert.equal(new Set(groups[k]).size, n, k);
    assert.ok(groups[k].every(Boolean));
  }
  assert.ok(groups.market.includes("fa_18e_block_#1002341"));
  assert.ok(groups.skin.includes("jp_destroyer_sagiri/jp_camo_pink_stripes"));
});

test("Quirrel: empty, partial and complete catalogues; native categories and type filters", { skip: !WTO_SQ || !WTO_TEST_OUTPUT }, () => {
  const file = join(mkdtempSync(join(WTO_TEST_OUTPUT, "catalog-")), "check.nut");
  const body = file => src(file).split("\n").filter(l => !/^(import|from|return) /.test(l)).join("\n");
  const checks = [
    "let { split_by_chars } = require(\"string\")",
    "let utf8ToLower = @(s) s.tolower()",
    "let loc = @(x, d = null) d ?? \"占位\"",
    ids.replace("return {", "let fallback = {"),
    src("catalogmeta").replace("return {", "let metadata = {"),
    body("catalogmodel"), body("cataloggroups"),
    "let names = catalogIds(\"decal\")",
    "foreach (id in names) {",
    "  let [category, group] = decalGroup(id)",
    "  assert(category != \"\" && group != \"\" && decalName(id) != \"\")",
    "}",
    "assert(decalName(\"test_name_decal\") == \"test name decal\")",
    "assert(decalGroup(\"10th_anniversary_decal\")[1] == \"holidays\")",
    "assert(missingLabel(\"ship_flag_uk_01\", \"flag\").contains(\"Ship Flag UK 01\"))",
    "let absent = [\"ussr_tank_emblem_02\", \"jp_aikoku_7th_sensha_rentai\", \"jp_hinomaru_5st_sensha_rentai\", \"jp_ko_23rd_sensha_rentai_china\", \"jp_narrow_red_14th_sensha_rentai_burma\"]",
    "let deployed = names.filter(@(id) !absent.contains(id))",
    "assert(deployed.len() == 4108)",
    "let projection = { categories = [\"special\"], catToGroupNames = { special = [\"other\"] }, catToGroups = { special = { other = deployed } } }",
    "let stub = { lod0 = \"star\", lod1 = \"star\", getBlockName = @() \"ny_ripley_decal\" }",
    "indexDecalTextures({blockCount = @() 1, getBlock = @(_) stub})",
    "let nativeRows = extendGroups(projection, \"decal\", \"tank\")",
    "assert(nativeRows.missing.len() == 6)",
    "assert(nativeRows.catToGroups.special.other.len() == 4107)",
    "assert(matchesMissing(\"ussr_tank_emblem_02\", {searchName = \"占位\"}))",
    "assert(matchesMissing(\"ny_ripley_decal\", {searchName = \"ny_ripley\"}))",
    "assert(nativeRows.missing.ussr_tank_emblem_02.category == \"ussr\")",
    "assert(nativeRows.missing.jp_aikoku_7th_sensha_rentai.group == \"tanks\")",
    "assert(nativeRows.missing.ny_ripley_decal.wtoMissing)",
    "assert(deployed.len() == 4108)",
    "const DAMAGE_DECALS_CATEGORY_ID = 0",
    "let getDamageDecalTypeById = @(_) null",
    "let testMenu = {",
    "  filtersOptions = { onlyRecieved = false },",
    "  getDecorCache = @() nativeRows,",
    "  wtoKind = @() \"decal\",",
    "  wtoDamageTab = @() false,",
    readFileSync(join(import.meta.dirname, "../client/gui-patches/native-decor-groups/replace-cache.nut"), "utf8").split("  function missingButtons")[1].split("  wtoDamageTab")[0].replace("(cat =", "function missingButtons(cat ="),
    "}",
    "testMenu.filtersOptions.searchName <- \"占位\"",
    "let hits = testMenu.missingButtons()",
    "assert(hits.len() == 6 && hits[0].slotText == \"[占位]\")",
    "assert(hits[0].decoratorId == \"\" && hits[0]?.onClick == null)",
    "assert(testMenu.missingButtons(\"japan\", \"tanks\").len() == 4)",
    "testMenu.filtersOptions.searchName = \"ussr_tank_emblem_02\"",
    "assert(testMenu.missingButtons().len() == 1)",
    "testMenu.filtersOptions.onlyRecieved = true",
    "assert(testMenu.missingButtons().len() == 0)",
    "local total = 0",
    "foreach (kind in fallback.keys()) {",
    "  let data = catalogIds(kind)",
    "  assert(data.len() > 0)",
    "  total += data.len()",
    "  assert(missingIds(kind, {}).len() == data.len())",
    "  assert(missingIds(kind, { [data[0]] = true }).len() == data.len() - 1)",
    "  let all = {}",
    "  foreach (id in data) all[id] <- true",
    "  assert(missingIds(kind, all).len() == 0)",
    "}",
    "assert(total == 20176)",
    "let empty = { categories = [], catToGroups = {}, catToGroupNames = {} }",
    "assert(extendGroups(empty, \"decal\").missing.len() == 4113)",
    "assert(extendGroups(empty, \"flag\").missing.len() == 263)",
    "assert(extendGroups(empty, \"attachable\", \"tank\").missing.len() == 433)",
    "assert(extendGroups(empty, \"attachable\", \"ship\").missing.len() == 55)",
    "assert(extendGroups(empty, \"attachable\", \"boat\").missing.len() == 38)",
    "assert(empty.categories.len() == 0)",
    "let live = { categories = [\"common\"], catToGroups = { common = { other = [\"back_01\"] } }, catToGroupNames = { common = [\"other\"] } }",
    "let complete = extendGroups(live, \"decal\")",
    "assert(complete.missing.len() == 4112 && !(\"back_01\" in complete.missing))",
    "assert(live.categories.len() == 1 && live.catToGroups.common.other.len() == 1)",
    "assert(!matchesMissing(\"example\", { onlyRecieved = true }))",
    "assert(matchesMissing(\"Example\", { searchName = \"EXAM\" }))",
    "local inputs = []",
    "local DataBlock = @() { tryLoad = @(path) path == \"dldata/downloadable_skins.blk\",",
    "  blockCount = @() inputs.len(), getBlock = @(i) inputs[i] }",
    "let findItemById = @(_) null",
    "local invalidate = null",
    "let eventbus_subscribe = @(_, cb) invalidate = cb",
    body("catalogskins"),
    readFileSync(join(import.meta.dirname, "../client/gui-patches/native-skin-placeholders/replace-index.nut"), "utf8").split("function delayedDownloadEnabledMsg")[0],
    "let testUnit = \"fa_18e_block_\"",
    "let rows = []",
    "appendSkinCatalogRows(testUnit, [], rows)",
    "assert(rows.len() > 0 && rows.filter(@(r) r.enabled).len() == 0)",
    "let liveRows = []",
    "let decs = [null, { id = \"live\", getCouponItemdefId = @() 1002341 }]",
    "appendSkinCatalogRows(testUnit, decs, liveRows)",
    "assert(liveRows.len() == rows.len() - 1 && decs.len() == 2)",
    "let shopCountriesList = []",
    "let getUnitName = @(id) id",
    "let getAircraftByName = @(_) null",
    "let getUnitCountry = @(_) \"\"",
    "let getEsUnitType = @(_) 0",
    "function mockProfile(skins, totalReceived) {",
    readFileSync(join(import.meta.dirname, "../client/gui-patches/native-profile-camos/replace-merge.nut"), "utf8"),
    "}",
    "let snapshot = mockProfile([], 0)",
    "assert(snapshot.skins.len() == 14406 && snapshot.totalReceived == 0)",
    "assert(snapshot.skins.findvalue(@(r) !r.wtoMissing || r.isUnlocked) == null)",
    "indexDecalTextures({blockCount = @() 1, getBlock = @(_) { getBlockName = @() \"ny_new_fixture\" }})",
    "let rebuilt = extendGroups(projection, \"decal\", \"tank\")",
    "assert(rebuilt.missing.len() == 6 && !(\"ny_ripley_decal\" in rebuilt.missing))",
    "assert(rebuilt.missing.ny_new_fixture.group == \"holidays\")",
    "indexDecalTextures({blockCount = @() 0})",
    "assert(extendGroups(projection, \"decal\", \"tank\").missing.len() == 5)",
    "function download(raw, model, leaf, title) {",
    "  return { getBlockName = @() raw, modelName = model, mangledID = leaf, name = title, blockCount = @() 1 }",
    "}",
    "inputs = [download(\"fixture#red\", \"new_unit\", \"red\", \"Paint\"), download(\"fixture#red\", \"new_unit\", \"red\", \"Paint\"),",
    "  download(\"fixture#blue\", \"new_unit\", \"red\", \"Paint\"), download(\"opaque\", \"new_unit\", null, \"Opaque\")]",
    "invalidate(null)",
    "let fresh = mockProfile([], 0)",
    "assert(fresh.skins.len() == snapshot.skins.len() + 3)",
    "let options = []",
    "appendSkinCatalogRows(\"new_unit\", [{ id = \"new_unit/red\", getCouponItemdefId = @() null }], options)",
    "assert(options.len() == 2 && !options[0].enabled)",
    "assert(fresh.skins.findvalue(@(s) s.skinId == \"new_unit/blue\").searchSkinId.contains(\"fixture#blue\"))",
    "assert(fresh.skins.findvalue(@(s) s.skinId == \"i_180#40124\") == null)",
    "assert(cachedSkinEntries().len() >= 3)",
    "assert(cachedSkinsForUnit(\"new_unit\").len() == 3)",
    "assert(isCachedSkin(\"new_unit/red\") && !isCachedSkin(\"new_unit/missing\"))",
    "assert(resolveSkinName(\"new_unit/red\") == \"Paint\")",
    // Verify safe degradation when player has NO local dldata cache or optional BLK files.
    "let missingDataBlock = @() { tryLoad = @(_) false, blockCount = @() 0, getBlock = @(_) null }",
    "let savedDataBlock = DataBlock",
    "DataBlock = missingDataBlock",
    "invalidate(null)",
    "assert(cachedSkinEntries().len() == 0)",
    "assert(cachedSkinsForUnit(\"new_unit\").len() == 0)",
    "assert(!isCachedSkin(\"new_unit/red\"))",
    "let noCacheRows = []",
    "appendSkinCatalogRows(testUnit, [], noCacheRows)",
    "assert(noCacheRows.len() > 0 && noCacheRows.filter(@(r) r.enabled).len() == 0)",
    "let noCacheProfile = mockProfile([], 0)",
    "assert(noCacheProfile.skins.len() > 0 && noCacheProfile.skins.findvalue(@(r) !r.wtoMissing || r.isUnlocked) == null)",
    "assert(resolveSkinName(\"test_unit/no_cache_skin\") == \"No Cache Skin\")",
    "DataBlock = savedDataBlock",
    "invalidate(null)",
    "print(\"CATALOG_OK\")",
  ];
  // Optional private fixture: ID tuples only, no game textures or user data.
  if (process.env.WTO_CATALOG_FIXTURE) {
    const data = JSON.parse(readFileSync(process.env.WTO_CATALOG_FIXTURE, "utf8"));
    const live = new Set(data.decals);
    assert.equal(live.size, 4108);
    assert.deepEqual(groups.decal.filter(id => !live.has(id)).sort(), [
      "jp_aikoku_7th_sensha_rentai", "jp_hinomaru_5st_sensha_rentai", "jp_ko_23rd_sensha_rentai_china",
      "jp_narrow_red_14th_sensha_rentai_burma", "ussr_tank_emblem_02",
    ]);
    assert.equal(data.skins.length, 1960);
    checks.pop();
    checks.push("inputs.clear()", ...data.skins.map(row =>
      "inputs.append(download(" + row.map(x => JSON.stringify(x)).join(",") + "))"),
      "invalidate(null)",
      "let realistic = mockProfile([], 0)",
      "assert(realistic.skins.len() == 14406)",
      "local matches = 0",
      "foreach (rowsForUnit in skinRowsFor())",
      "  foreach (r in rowsForUnit)",
      "    if (r.cached) matches++",
      "assert(matches == 1960)",
      "let native = catalogIds(\"skin\").map(@(id) { skinId = id })",
      "let realCount = native.len()",
      "let combined = mockProfile(native, 0)",
      "assert(combined.skins.len() == 14406)",
      "assert(combined.skins.slice(realCount).filter(@(s) s.skinId.contains(\"/\")).len() == 636)",
      "let f11 = []",
      "appendSkinCatalogRows(\"f11f_1_late\", [{ id = \"f11f_1_late/blue_angels\", getCouponItemdefId = @() null }], f11)",
      "assert(f11.filter(@(r) r.text.contains(\"blue_angels\")).len() == 1)",
      "assert(f11.findvalue(@(r) r.text.contains(\"blue_angels_tomoe\")) != null)",
      "print(\"CATALOG_OK\")",
    );
  }
  writeFileSync(file, checks.join("\n"), { flag: "wx" });
  assert.match(execFileSync(WTO_SQ, [file], { encoding: "utf8" }), /CATALOG_OK/);
});
