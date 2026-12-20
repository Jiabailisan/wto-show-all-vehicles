import "DataBlock" as DataBlock
from "eventbus" import eventbus_subscribe
from "%scripts/items/itemsManagerModule.nut" import findItemById
from "%scripts/dagui_library.nut" import *
from "%scripts/jiabailisan/catalogmodel.nut" import catalogIds, placeholderLabel, humanizeId

// Only explicit coupon links are aliases. Equal unit names alone are not evidence.
let couponLinks = {
  [40113] = "mig-15/ussr_gagarin",
  [40114] = "f9f-2/armstrong",
  [40115] = "pv_2d/olathe",
  [40116] = "ussr_a_12_mk_2_matilda_2A_F96/ussr_camo_green_brown_lines",
  [40121] = "germ_sdkfz_234_3/hinterhalt_man",
  [40124] = "i_180/green",
  [40125] = "ju-388j/gray",
  [40126] = "germ_vsw_flak_41/hinterhalt_man",
  [40127] = "us_merkava_mk_1/isr_camo_threecolor",
  [40128] = "ussr_mpk_122bis/arctic_patrol_spots",
  [40129] = "uk_cruiser_tiger/town_spots_tiger",
}

local byUnit = null
local cachedList = null
local cachedByUnit = null
local cachedByKey = null
local cachedNames = null
local skinLocBlk = null

function tryLocSkin(key) {
  let val = loc(key, "")
  return (val != "" && val != key && val != $"#{key}") ? val : ""
}

function getSkinLocBlk() {
  if (skinLocBlk == null) {
    let blk = DataBlock()
    blk.tryLoad("config/skins_localization.blk")
    skinLocBlk = blk
  }
  return skinLocBlk
}

function isDigits(s) {
  if (s == "")
    return false
  for (local i = 0; i < s.len(); ++i) {
    let c = s[i]
    if (c < '0' || c > '9')
      return false
  }
  return true
}

function buildSkinIndex() {
  let units = {}
  let keys = {}
  let cached = []
  let cachedKeys = {}
  let cachedUnits = {}
  let names = {}

  function put(key, unit, label, coupon = null) {
    if (unit == "" || label == "" || key in keys)
      return
    if (unit not in units)
      units[unit] <- []
    let row = { key, unit, leaf = label, label, coupon, cached = false, raw = "", dlName = "" }
    keys[key] <- row
    units[unit].append(row)
  }

  foreach (kind in ["skin", "downloaded"])
    foreach (id in catalogIds(kind)) {
      let pos = id.indexof("/")
      if (pos != null)
        put(id, id.slice(0, pos), id.slice(pos + 1))
    }

  let downloads = DataBlock()
  if (downloads.tryLoad("dldata/downloadable_skins.blk"))
    for (local i = 0; i < downloads.blockCount(); ++i) {
      let b = downloads.getBlock(i)
      let raw = b.getBlockName()
      let pos = raw.indexof("#")
      let unit = b?.modelName ?? (pos == null ? "" : raw.slice(0, pos))
      // Two F11F paint schemes share mangledID; preserve the distinct source suffix.
      let leaf = pos != null ? raw.slice(pos + 1) : (b?.mangledID ?? raw)
      if (leaf == "" || unit == "")
        continue
      let isCached = b.blockCount() > 0 || b?.lod0 != null
      let dlName = (b?.name ?? "") != "" && b.name != leaf ? b.name : ""
      let key = $"{unit}/{leaf}"
      put(key, unit, leaf)
      let row = keys[key]
      row.raw = raw
      row.cached = isCached
      if (dlName != "") {
        row.dlName = dlName
        row.label = $"{dlName} ({leaf})"
        names[key] <- dlName
      }
      if (isCached && !(key in cachedKeys)) {
        cachedKeys[key] <- true
        cached.append(row)
        if (unit not in cachedUnits)
          cachedUnits[unit] <- []
        cachedUnits[unit].append(row)
      }
    }

  foreach (id in catalogIds("market")) {
    let [unit, couponStr] = id.split("#")
    if (unit != "" && isDigits(couponStr)) {
      let couponNum = couponStr.tointeger()
      let existing = keys?[$"{unit}/{couponStr}"]
      if (existing != null) {
        existing.coupon = couponNum
        continue
      }
      put(id, unit, couponStr, couponNum)
    }
  }
  let market = DataBlock()
  if (market.tryLoad("config/skins_market.blk"))
    for (local i = 0; i < market.blockCount(); ++i) {
      let entry = market.getBlock(i)
      let couponVal = entry?.marketplaceItemdefId
      if (typeof couponVal == "integer") {
        let unit = entry.getBlockName()
        let key = $"{unit}#{couponVal}"
        let existing = keys?[$"{unit}/{couponVal}"]
        if (existing != null) {
          existing.coupon = couponVal
          continue
        }
        put(key, unit, couponVal.tostring(), couponVal)
      }
    }

  byUnit = units
  cachedList = cached
  cachedByUnit = cachedUnits
  cachedByKey = cachedKeys
  cachedNames = names
}

function ensureIndex() {
  if (byUnit == null)
    buildSkinIndex()
}

function skinRowsFor(unit = null) {
  ensureIndex()
  return unit == null ? byUnit : (byUnit?[unit] ?? [])
}

function cachedSkinEntries() {
  ensureIndex()
  return cachedList
}

function cachedSkinsForUnit(unitName) {
  ensureIndex()
  return cachedByUnit?[unitName] ?? []
}

function isCachedSkin(skinId) {
  ensureIndex()
  return skinId in cachedByKey
}

function resolveSkinName(skinId, fallbackLabel = "") {
  let direct = tryLocSkin(skinId)
  if (direct != "")
    return direct
  let locBlk = getSkinLocBlk()
  let mappedKey = locBlk?[skinId]
  if (typeof mappedKey == "string" && mappedKey != "") {
    let mapped = tryLocSkin(mappedKey)
    if (mapped != "")
      return mapped
  }
  ensureIndex()
  if (skinId in cachedNames)
    return cachedNames[skinId]
  let slash = skinId.indexof("/")
  if (slash != null) {
    let unit = skinId.slice(0, slash)
    let leaf = skinId.slice(slash + 1)
    foreach (suffix in ["_tomoe", "_dmm"])
      if (leaf.endswith(suffix)) {
        let baseLeaf = leaf.slice(0, leaf.len() - suffix.len())
        let baseId = $"{unit}/{baseLeaf}"
        let baseDirect = tryLocSkin(baseId)
        if (baseDirect != "")
          return $"{baseDirect} ({leaf})"
        let baseMappedKey = locBlk?[baseId]
        if (typeof baseMappedKey == "string" && baseMappedKey != "") {
          let baseMapped = tryLocSkin(baseMappedKey)
          if (baseMapped != "")
            return $"{baseMapped} ({leaf})"
        }
      }
  }
  if (fallbackLabel != "")
    return fallbackLabel
  if (slash != null)
    return humanizeId(skinId.slice(slash + 1))
  return skinId
}

function eachMissingSkin(rows, seen, coupons, emit) {
  foreach (row in rows) {
    let { key, unit, label, raw, coupon, cached } = row
    if (key in seen || (raw != "" && raw in seen))
      continue
    if (coupon != null) {
      if (coupon.tostring() in coupons)
        continue
      let resource = findItemById(coupon)?.getMetaResource() ?? couponLinks?[coupon]
      if (resource != null && (resource in seen || $"{unit}/{resource}" in seen))
        continue
      coupons[coupon.tostring()] <- true
    }
    seen[key] <- true
    if (raw != "")
      seen[raw] <- true
    let resolved = coupon != null ? $"{loc("wto/showAllVehicles/catmarket")} #{coupon}"
      : resolveSkinName(key, label)
    let text = cached ? $"[{loc("wto/showAllVehicles/cacheSkin")}] {resolved}" : placeholderLabel(resolved)
    emit(row, text)
  }
}

eventbus_subscribe("on_dl_content_skins_invalidate", function(_) {
  byUnit = null
  cachedList = null
  cachedByUnit = null
  cachedByKey = null
  cachedNames = null
  skinLocBlk = null
})

return { skinRowsFor, cachedSkinEntries, cachedSkinsForUnit, isCachedSkin, resolveSkinName, eachMissingSkin }
