    let imageType = tab.id
    let hasNativeFooter = (item?.marketplaceItemdefId != null && getUnlockCost(item.unlockId).isZero())
      || (item?.marketplaceItemdefId == null && getUnlockConditions(getUnlockById(item.unlockId)?.mode).len() > 0)
    if ((forceObtain || (footer && !hasNativeFooter)) && !item.enabled && (item?.unlockId ?? "") != "") {
      wtoObtain({ id = item.unlockId, kind = imageType == "pilotIcon" ? "pilot" : "frame" }, function() {
        broadcastEvent("UnlocksCacheInvalidate")
      })
      return
    }