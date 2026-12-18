    if ((option?.unlockId ?? "") != "")
      return { label = loc(current().id == "pilotIcon"
        ? "wto/showAllVehicles/obtainAvatar" : "wto/showAllVehicles/obtainFrame") }
    let hasCoupon = option?.marketplaceItemdefId != null
