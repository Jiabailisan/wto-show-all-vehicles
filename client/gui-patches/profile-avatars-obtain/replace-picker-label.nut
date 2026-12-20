    let hasCoupon = option?.marketplaceItemdefId != null
    if (hasCoupon && getUnlockCost(option.unlockId).isZero())
      return { label = loc(getInventoryItemById(option.marketplaceItemdefId) == null
        ? "msgbox/btn_find_on_marketplace" : "item/consume/coupon") }
    if (!hasCoupon && getUnlockConditions(getUnlockById(option.unlockId)?.mode).len())
      return { label = loc(isUnlockFav(option.unlockId) ? "preloaderSettings/untrackProgress"
        : "preloaderSettings/trackProgress") }
    if ((option?.unlockId ?? "") != "")
      return { label = loc(current().id == "pilotIcon"
        ? "wto/showAllVehicles/obtainAvatar" : "wto/showAllVehicles/obtainFrame") }
    return {}