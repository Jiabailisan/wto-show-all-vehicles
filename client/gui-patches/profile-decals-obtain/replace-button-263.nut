    decal != null && isInMenu.get() && !decal.isUnlocked()
      ? { id = "btn_wto_obtain_decal", text = loc("wto/showAllVehicles/obtainDecal") } : null
    canBuy ? { id = "btn_buy_decorator", text = resolveColorTags(buyText) } : null
