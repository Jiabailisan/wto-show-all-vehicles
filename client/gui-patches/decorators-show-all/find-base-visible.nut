    isVisible = function(block, decorator) {
      if (!block)
        return true
      if (!this.isAllowed(block.getBlockName()))
        return false
      if (block?.psn && !isSony)
        return false
      if (block?.ps_plus && !hasPremium())
        return false
      if (block?.showByEntitlement && !has_entitlement(block.showByEntitlement))
        return false
      if (block.getAllByName("hideForLang").indexof(getLanguageName()) != null)
        return false
      foreach (feature in block.getAllByName("reqFeature"))
        if (!hasFeature(feature))
          return false
      foreach (feature in block.getAllByName("hideFeature"))
        if (hasFeature(feature))
          return false

      if (!this.isPlayerHaveDecorator(decorator.id)) {
        local isVisibleOnlyUnlocked = block?.hideUntilUnlocked || !decorator.canReceive()
        if (block?.beginDate || block?.endDate)
          isVisibleOnlyUnlocked = !time.isInTimerangeByUtcStrings(block?.beginDate, block?.endDate)
        if (isVisibleOnlyUnlocked)
          return false
      }
      return true
    }