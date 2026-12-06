function isUnlockVisible(unlockBlk, needCheckVisibilityByPlatform = true) {
  if (!unlockBlk || unlockBlk?.hidden)
    return false

  if (unlockBlk?.hideFeature != null && hasFeature(unlockBlk.hideFeature))
    return false