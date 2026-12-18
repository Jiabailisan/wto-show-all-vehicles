    page.isDecalShown = true
    publish()
    let shownDecal = getShownDecal(page)
    if (params?.menu && isInMenu.get() && shownDecal != null && !shownDecal.isUnlocked())
      openRightClickMenu([{ text = loc("wto/showAllVehicles/obtainDecal"),
        action = @() grantProfileDecal(shownDecal) }], null)
