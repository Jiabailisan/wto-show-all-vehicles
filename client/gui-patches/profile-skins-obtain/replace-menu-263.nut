  function skin(p) {
    let id = p.id
    selectSkin(id)
    let desc = skinsPageScreen.get().desc
    if (p?.menu && desc?.id == id && desc.canPreview && !desc.unlocked)
      openRightClickMenu([{ text = loc("wto/showAllVehicles/obtainSkin"),
        action = @() grantProfileSkin(id) }], null)
  }
