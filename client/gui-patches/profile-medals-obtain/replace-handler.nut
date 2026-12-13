    if (medalsObj.getValue() != selectedIndex)
      medalsObj.setValue(selectedIndex)
    else
      this.onMedalSelect(medalsObj)
    this.isPageFilling = false
  }

  function grantMedal(name) {
    if (!this.isOwnStats || !name || this.isMedalUnlocked(name))
      return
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
                let medalsObj = self.scene.findObject("medals_zone")
                if (checkObj(medalsObj))
                  self.onMedalSelect(medalsObj)
              }
            }
          )
        }
      },
      { id = name, kind = "medal" }
    )
  }

  function onObtainCurrentMedal(_obj) {
    if (!this.isOwnStats)
      return
    let medalsObj = this.scene.findObject("medals_zone")
    local name = null
    if (checkObj(medalsObj)) {
      let idx = medalsObj.getValue()
      let itemObj = idx >= 0 && idx < medalsObj.childrenCount() ? medalsObj.getChild(idx) : null
      name = checkObj(itemObj) ? itemObj?.id : null
    }
    if (!name && this.selectedMedal?.country)
      name = this.selectedMedal?[this.selectedMedal.country]
    this.grantMedal(name)
  }

  function onMedalRightClick(obj) {
    if (!this.isOwnStats || !obj?.isValid())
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
    let name = checkObj(targetChild) ? targetChild?.id : null
    if (!name || this.isMedalUnlocked(name))
      return
    if (targetIdx >= 0 && obj.getValue() != targetIdx)
      obj.setValue(targetIdx)
    let self = this
    openRightClickMenu([{
      text = loc("wto/showAllVehicles/obtainMedal")
      action = @() self.grantMedal(name)
    }], this)
  }