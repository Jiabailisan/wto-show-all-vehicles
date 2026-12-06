    if (medalsObj.getValue() != selectedIndex)
      medalsObj.setValue(selectedIndex)
    else
      this.onMedalSelect(medalsObj)
    this.isPageFilling = false
  }

  function onMedalRightClick(obj) {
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
    let name = checkObj(targetChild) && targetChild?.id
    if (!name || isUnlockOpened(name))
      return
    if (targetIdx >= 0 && obj.getValue() != targetIdx)
      obj.setValue(targetIdx)
    let self = this
    ActionsList.open(targetChild, {
      handler = null
      closeOnUnhover = false
      actions = [{
        actionName = "wto_obtain_medal"
        text = loc("wto/showAllVehicles/obtainMedal")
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
                      self.updateMedalsList()
                  }
                )
              }
            },
            { id = name, kind = "medal" }
          )
        }
      }]
      cssParams = { ["min-width"] = "1@mainMenuButtonWidth" }
    })
  }