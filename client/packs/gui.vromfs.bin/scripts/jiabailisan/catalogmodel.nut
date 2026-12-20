import "%scripts/jiabailisan/catalogids.nut" as fallback
import "%scripts/jiabailisan/catalogmeta.nut" as metadata
from "string" import split_by_chars
from "%scripts/dagui_library.nut" import *

// ID-only inventory for native list views. Never register fallback entries as decorators.
let cache = {}
let indexedDecals = {}
let acronyms = {
  us = "US", usa = "USA", ussr = "USSR", uk = "UK", raf = "RAF", usaf = "USAF",
  usmc = "USMC", usn = "USN", jasdf = "JASDF", jgsdf = "JGSDF", jmsdf = "JMSDF",
  ijnaf = "IJNAF", ijn = "IJN", ija = "IJA", idf = "IDF", iaf = "IAF",
  raaf = "RAAF", rcaf = "RCAF", rn = "RN", wt = "WT", dmm = "DMM", bp = "BP",
  sqn = "SQN", bg = "BG", bw = "BW", jg = "JG", kg = "KG", zg = "ZG",
  gv = "GV", iap = "IAP", giap = "GIAP", pz = "Pz", pzjg = "PzJg",
  ii = "II", iii = "III", iv = "IV", vi = "VI", vii = "VII", viii = "VIII", ix = "IX",
}

function catalogIds(kind) {
  if (kind not in cache) {
    let ids = []
    foreach (chunk in fallback?[kind] ?? [])
      ids.extend(split_by_chars(chunk, "|"))
    if (kind == "decal")
      ids.extend(indexedDecals.keys())
    cache[kind] <- freeze(ids)
  }
  return cache[kind]
}

function missingIds(kind, seen) {
  return catalogIds(kind).filter(@(id) !(id in seen))
}

let placeholderLabel = @(id) "".concat("[", loc("wto/showAllVehicles/catMissing"), "] ", id)
let catalogMeta = @(kind, id) metadata?[kind]?[id] ?? ""

function humanizeId(id) {
  let parts = split_by_chars(id, "_")
  let words = parts.map(function(w) {
    let lw = w.tolower()
    if (lw in acronyms)
      return acronyms[lw]
    return w.len() > 1 ? $"{w.slice(0, 1).toupper()}{w.slice(1)}" : w.toupper()
  })
  return " ".join(words, true)
}

function tryLocKey(key) {
  let val = loc(key, "")
  return (val != "" && val != key && val != $"#{key}") ? val : ""
}

let textureFallbacks = {}
function indexDecalTextures(index) {
  textureFallbacks.clear()
  indexedDecals.clear()
  if ("decal" in cache)
    cache.$rawdelete("decal")
  for (local i = 0; i < index.blockCount(); ++i) {
    let b = index.getBlock(i)
    let id = b.getBlockName()
    if (id != "" && catalogMeta("decal", id) == "")
      indexedDecals[id] <- true
    if ((b?.lod0 == "star" || b?.lod0 == "panther") && b?.lod1 == b.lod0)
      textureFallbacks[b.getBlockName()] <- true
  }
}
let missingTexture = @(id) id in textureFallbacks

function decalName(id) {
  let exact = tryLocKey($"decals/{id}")
  if (exact != "")
    return exact
  let custom = tryLocKey($"wto/decal/{id}")
  if (custom != "")
    return custom
  foreach (suffix in ["_tomoe", "_dmm"])
    if (id.endswith(suffix)) {
      let stem = id.slice(0, id.len() - suffix.len())
      let baseLoc = tryLocKey($"decals/{stem}")
      if (baseLoc != "")
        return $"{baseLoc} ({suffix.slice(1)})"
      let baseCustom = tryLocKey($"wto/decal/{stem}")
      if (baseCustom != "")
        return $"{baseCustom} ({suffix.slice(1)})"
    }
  return " ".join(split_by_chars(id, "_"), true)
}

function decalGroup(id) {
  let meta = catalogMeta("decal", id)
  if (meta != "")
    return split_by_chars(meta, "|")
  let s = id.tolower()
  if (s.startswith("ny_") || s.indexof("anniversary") != null || s.indexof("holiday") != null
      || s.indexof("xmas") != null || s.indexof("halloween") != null || s.indexof("valentine") != null)
    return ["special", "holidays"]
  if (s.startswith("bp_") || s.indexof("battle_pass") != null)
    return ["special", "battle_pass"]
  if (s.indexof("tournament") != null || s.indexof("esport") != null || s.indexof("thunder_league") != null)
    return ["special", "tournament"]
  if (s.startswith("roundel_") || s.indexof("_roundel") != null || s.indexof("cockade") != null)
    return ["common", "roundels"]
  if (s.startswith("flag_") || s.endswith("_flag") || s.endswith("_flag_decal") || s.startswith("ball_"))
    return ["common", "un_flags"]
  if (s.startswith("counter_") || s.startswith("counters_"))
    return ["common", "counters"]
  if (s.startswith("number_") || s.startswith("digit_"))
    return ["common", "numbers"]
  if (s.indexof("pinup") != null)
    return ["special", "pinups"]
  if (s.indexof("shark") != null || s.indexof("jaws") != null)
    return ["special", "jaws"]
  if (s.indexof("snail") != null)
    return ["special", "snails"]
  return ["special", "other"]
}

function missingLabel(id, kind = "decal") {
  if (kind == "decal")
    return catalogMeta("decal", id) == "" ? placeholderLabel(id)
      : placeholderLabel($"{decalName(id)} ({id})")
  local name = ""
  if (kind == "attachable")
    name = tryLocKey($"attachables/{id}")
  else if (kind == "flag") {
    name = tryLocKey($"flags/{id}")
    if (name == "")
      name = tryLocKey($"decals/{id}")
  }
  else if (kind == "damage") {
    name = tryLocKey($"decals/damage/{id}")
    if (name == "")
      name = tryLocKey($"damageDecals/{id}")
  }
  if (name == "")
    return placeholderLabel(catalogMeta(kind, id) == "" ? id : $"{humanizeId(id)} ({id})")
  return placeholderLabel($"{name} ({id})")
}

return { catalogIds, catalogMeta, placeholderLabel, missingIds, decalName, decalGroup, missingTexture, indexDecalTextures, missingLabel, humanizeId }
