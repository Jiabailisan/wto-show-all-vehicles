    let view = {
      title = loc($"{name}/name")
      image = getUnlockableMedalImage(name, true)
      unlockProgress = progressData?.value ?? 0
      hasProgress = progressData?.show ?? false
      mainCond = getUnlockMainCondDescByCfg(config, { showSingleStreakCondText = true })
      multDesc = getUnlockMultDescByCfg(config)
      conds = getUnlockCondsDescByCfg(config)
      rewardText = rewardText != "" ? rewardText : null
      canObtain = this.isOwnStats && !this.isMedalUnlocked(name)
    }