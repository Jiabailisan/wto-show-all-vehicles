  function onBuyDecorator() {
    let decor = this.getCurrentDecal()
    if (!decor)
      return
    askPurchaseDecorator(decor, null)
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
      ? this.decalsCache.findvalue(@(v) v.decal.id == decalId)?.decal
      : this.getCurrentDecal()
    if (!decor || decor.isUnlocked())
      return
    let unlockId = (decor?.unlockId ?? "") != "" ? decor.unlockId : decor.id
    let resKey = decor.id
    let self = this
    ActionsList.open(targetChild ?? obj, {
      handler = null
      closeOnUnhover = false
      actions = [{
        actionName = "wto_obtain_profile_decal"
        text = loc("wto/showAllVehicles/obtainDecal")
        show = true
        disabled = false
        icon = "#ui/gameuiskin#sh_unlockachievement.svg"
        action = function() {
          matchingApiFunc("wto_mod.show_all_vehicles.grant_unlock",
            function(resp) {
              if (resp?.ok) {
                addTask(
                  char_send_action_and_load_profile("cln_upd_entitlements_full"),
                  { showProgressBox = false },
                  function() {
                    broadcastEvent("UnlocksCacheInvalidate")
                    broadcastEvent("ProfileUpdated")
                    if (self?.isValid())
                      self.onDecalsCategorySelect(self.selectedCategory)
                  }
                )
              }
            },
            { id = unlockId, resourceKey = resKey, kind = "decal" }
          )
        }
      }]
      cssParams = { ["min-width"] = "1@mainMenuButtonWidth" }
    })
  }