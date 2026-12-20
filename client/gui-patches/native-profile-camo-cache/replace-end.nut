  foreach (row in cachedSkinEntries()) {
    let skinId = row.key
    if (skinId in skinsCache)
      continue
    let unit = getAircraftByName(row.unit)
    if (!unit)
      continue
    skinsCache[skinId] <- {
      skinId
      country = getUnitCountry(unit)
      unitType = unit.unitType.armyId
      rank = unit.rank
      sortOrder = getEsUnitType(unit)
      isUnitBought = unit.isBought()
      isUnlocked = decoratorTypes.SKINS.isPlayerHaveDecorator(skinId)
      isRare = false
      rarityColor = "f1f1d6"
      marketplaceItemdefId = row.coupon
      unlockId = ""
      hideUntilUnlocked = false
      hideForLang = null
      reqFeature = null
    }
  }
}

function onEventItemsShopUpdate(_) {