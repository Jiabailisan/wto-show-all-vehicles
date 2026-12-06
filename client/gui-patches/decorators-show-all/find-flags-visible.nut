    isVisible = function(block, _decorator) {
      if ("unlockId" not in block)
        return false
      let unlock = getUnlockById(block.unlockId)
      if(unlock?.hideUntilUnlocked == true && !isUnlockOpened(block.unlockId))
        return false
      return true
    }