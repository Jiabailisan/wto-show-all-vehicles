function isSkinVisible(skinData) {
  let { isUnlocked, hideForLang, reqFeature, hideUntilUnlocked } = skinData
  if (hideForLang?.indexof(getLanguageName()) != null)
    return false