    if (this.draft == null || !this.headerPicker)
      return
    let item = getProfileHeaderBackgrounds().findvalue(@(entry) entry.id == id)
    if (item == null)
      return
    if (!(item?.wtoFree ?? false) && !isUnlockOpened(id)) {
      wtoObtain({ id, kind = "background" }, function() {
        broadcastEvent("UnlocksCacheInvalidate")
      })
      return
    }
    this.draft.appearance.background <- id
