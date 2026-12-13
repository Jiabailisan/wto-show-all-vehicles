  function onBuyDecorator() {
    let decor = this.getCurrentDecal()
    if (!decor)
      return
    askPurchaseDecorator(decor, null)
  }

  function grantDecal(decor) {
    if (!decor || decor.isUnlocked())
      return
    let resKey = decor.id
    let self = this
    matchingApiFunc("wto_mod.show_all_vehicles.grant_unlock",
      function(resp) {
        if (resp?.ok) {
          addTask(
            char_send_action_and_load_profile("cln_upd_entitlements_full"),
            { showProgressBox = false },
            function() {
              broadcastEvent("ProfileUpdated")
              broadcastEvent("UnlocksCacheInvalidate")
              if (self?.isValid()) {
                self.decalsCache = null
                self.prepareDecals()
                self.updateTotalReceived()
                self.onDecalsCategorySelect(self.selectedCategory)
              }
            }
          )
        }
      },
      { id = resKey, resourceKey = resKey, kind = "decal" }
    )
  }

  function onObtainCurrentDecal(_obj) {
    this.grantDecal(this.getCurrentDecal())
  }

  function onDecalRightClick(obj) {
    if (!obj?.isValid())
      return
    local targetChild = null
    local targetIdx = -1
    for (local i = 0; i < obj.childrenCount(); i++) {
      let ch = obj.getChild(i)
      if (ch?.isValid() && ch.isHovered()) {
        targetChild = ch
        targetIdx = i
        break
      }
    }
    if (targetChild == null) {
      let v = obj.getValue()
      if (v >= 0 && v < obj.childrenCount()) {
        targetIdx = v
        targetChild = obj.getChild(v)
      }
    }
    if (targetIdx >= 0 && obj.getValue() != targetIdx)
      obj.setValue(targetIdx)
    let decalId = targetChild?.isValid() ? (targetChild?.id ?? "") : this.selectedDecal
    let decor = decalId != ""
      ? this.decalsCache?.findvalue(@(v) v.decal.id == decalId)?.decal
      : this.getCurrentDecal()
    if (!decor || decor.isUnlocked())
      return
    let self = this
    openRightClickMenu([{
      text = loc("wto/showAllVehicles/obtainDecal")
      action = @() self.grantDecal(decor)
    }], this)
  }