    let unlocked = isMedalUnlocked(name)
    if (!isOwnStats && cb?.hideUntilUnlocked && !unlocked)
      continue
