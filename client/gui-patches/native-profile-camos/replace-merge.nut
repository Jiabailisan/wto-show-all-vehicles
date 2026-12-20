  let seen = {}
  let coupons = {}
  foreach (s in skins) {
    seen[s.skinId] <- true
    if (s?.marketplaceItemdefId != null)
      coupons[s.marketplaceItemdefId.tostring()] <- true
  }
  function addMissing(row, text) {
    let { key, raw } = row
    let unitId = row.unit
    let kind = row.coupon == null ? "skin" : "market"
    let unit = getAircraftByName(unitId)
    let country = unit == null ? "" : getUnitCountry(unit)
    let grouped = unit != null && shopCountriesList.contains(country)
    let unitName = grouped ? getUnitName(unitId) : unitId
    skins.append({
      skinId = key, unitName, skinName = text, wtoMissing = true
      searchSkinId = utf8ToLower($"{key} {raw}"), searchSkinName = utf8ToLower($"{unitName} {text}")
      country = grouped ? country : "wto_missing"
      unitType = grouped ? unit.unitType.armyId : kind
      sortOrder = grouped ? getEsUnitType(unit) : (kind == "market" ? 1 : 0)
      rank = unit?.rank ?? 0, isUnitBought = grouped && unit.isBought()
      isRare = false, isUnlocked = false
    })
  }
  foreach (rows in skinRowsFor())
    eachMissingSkin(rows, seen, coupons, addMissing)
  return { skins, totalReceived }
