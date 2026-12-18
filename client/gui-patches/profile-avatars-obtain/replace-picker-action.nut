    let imageType = tab.id
    if (footer && !item.enabled && (item?.unlockId ?? "") != "") {
      wtoObtain({ id = item.unlockId, kind = imageType == "pilotIcon" ? "pilot" : "frame" }, function() {
        broadcastEvent("UnlocksCacheInvalidate")
        broadcastEvent("ProfileUpdated")
      })
      return
    }
