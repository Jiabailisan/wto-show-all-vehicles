function isUnlockVisible(unlockBlk, needCheckVisibilityByPlatform = true) {
  if (!unlockBlk)
    return false

  let uType = unlockBlk?.type
  if (uType == "skin" || uType == "title" || uType == "pilot" || uType == "frame" || uType == "medal"
      || uType == "decal" || uType == "attachable" || uType == "background" || uType == "ship_flag" || uType == "flag")
    return true

  if (unlockBlk?.hidden)
    return false

  if (unlockBlk?.hideFeature != null && hasFeature(unlockBlk.hideFeature))
    return false