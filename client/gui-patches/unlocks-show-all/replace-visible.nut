function isUnlockVisible(unlockBlk, needCheckVisibilityByPlatform = true) {
  if (!unlockBlk || unlockBlk?.hidden)
    return false

  let uType = unlockBlk?.type
  if (uType == "skin" || uType == "title" || uType == "pilot" || uType == "frame" || uType == "medal" || uType == "decal" || uType == "attachable")
    return true

  if (unlockBlk?.hideFeature != null && hasFeature(unlockBlk.hideFeature))
    return false