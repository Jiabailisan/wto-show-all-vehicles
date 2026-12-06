function isSkinVisible(skinData) {
  return true
  let { isUnlocked, hideForLang, reqFeature, hideUntilUnlocked } = skinData
  if (hideForLang?.indexof(getLanguageName()) != null)
    return false