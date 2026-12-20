function canReceive(skinData) {
  let { marketplaceItemdefId, unlockId, skinId } = skinData
  return marketplaceItemdefId != null
    || getUnlockById(unlockId) != null
    || !getSkinCost(skinId).isZero()
}

function isSkinVisible(skinData) {
  let { isUnlocked, hideForLang, reqFeature, hideUntilUnlocked } = skinData
  if (hideForLang?.indexof(getLanguageName()) != null)
    return false

  if (reqFeature != null)
    foreach (feature in reqFeature)
      if (!hasFeature(feature))
        return false

  if (!isUnlocked && (hideUntilUnlocked || !canReceive(skinData)))
    return false

  return true
}