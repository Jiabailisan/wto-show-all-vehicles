    if (!decorator) {
      if (isPreviewedLiveSkin || skin?.wtoCached || (skinName in cachedLeaves))
        decorator = Decorator(skinBlockName, decoratorTypes.SKINS)
      else
        continue
    }