  let unlock = getUnlockById(name)
  if (!unlock)
    return { title = placeholderLabel(name), image = "#ui/gameuiskin#locked.svg", wtoMissing = true, canObtain = false,
      unlockProgress = 0, hasProgress = false, mainCond = "", multDesc = "", conds = "", rewardText = null }
