    if (medalsObj.getValue() != selectedIndex)
      medalsObj.setValue(selectedIndex)
    else
      this.onMedalSelect(medalsObj)
    this.isPageFilling = false
  }

  function onMedalRightClick(obj) {
    if (!obj?.isValid())
      return
    let idx = obj.getValue()
    let itemObj = idx >= 0 && idx < obj.childrenCount() ? obj.getChild(idx) : null
    let name = checkObj(itemObj) && itemObj?.id
    if (!name || isUnlockOpened(name))
      return
    let self = this
    ActionsList.open(obj, {
      handler = null
      closeOnUnhover = true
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