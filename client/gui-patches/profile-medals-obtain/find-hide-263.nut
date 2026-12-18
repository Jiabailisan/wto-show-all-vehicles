    let unlocked = isMedalUnlocked(name)
    if (cb?.hideUntilUnlocked && !unlocked)
      continue
