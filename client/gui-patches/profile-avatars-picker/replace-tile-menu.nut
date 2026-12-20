  let { hover, selectedFrame, obtainOpen } = stateFor(key)
  let obtainMenu = enabled ? null : button({ id = $"wtoObtain_{key}",
    text = loc(isAvatar ? "wto/showAllVehicles/obtainAvatar" : "wto/showAllVehicles/obtainFrame") },
    function() {
      obtainOpen.set(false)
      if (selected.get() == idx)
        act("obtain")
    })
