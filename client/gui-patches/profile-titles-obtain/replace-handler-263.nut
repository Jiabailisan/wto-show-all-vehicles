  function obtainTitle(idx, menu = false) {
    let item = this.titles?[idx]
    if (item == null || item.isOwn || !item.name)
      return
    let self = this
    if (menu) {
      openRightClickMenu([{ text = loc("wto/showAllVehicles/obtainTitleItem"),
        action = @() self.obtainTitle(idx) }], this)
      return
    }
    wtoObtain({ id = item.name, kind = "title" }, function() {
      broadcastEvent("ProfileUpdated")
      broadcastEvent("UnlocksCacheInvalidate")
      broadcastEvent("MyStatsUpdated")
      if (!self?.isValid() || titlePickerView.get() == null)
        return
      self.titles = self.titles.map(@(t) t.name == item.name ? { ...t, isOwn = true } : t)
      titlePickerView.set({ ...titlePickerView.get(), items = self.titles })
      self.selectTitle(selectedTitleInfo.get()?.idx ?? idx, false)
    })
  }

  function activateTitle(idx) {
