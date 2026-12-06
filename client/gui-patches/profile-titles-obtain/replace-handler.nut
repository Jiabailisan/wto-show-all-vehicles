  function onTitleClick(obj) {
    let title = this.getSelTitle(obj)
    if (this.isOwnTitle(title))
      this.setTitleAndGoBack(title)
  }

  function onTitleRightClick(obj) {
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
    if (!targetChild?.isValid())
      return
    if (targetIdx >= 0 && obj.getValue() != targetIdx)
      obj.setValue(targetIdx)
    let title = targetChild?.id ?? ""
    if (title == "" || this.isOwnTitle(title))
      return
    let self = this
    ActionsList.open(targetChild, {
      handler = null
      closeOnUnhover = false
      actions = [{
        actionName = "wto_obtain_title"
        text = loc("wto/showAllVehicles/obtainTitleItem")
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
                    clearStats()
                    broadcastEvent("UnlocksCacheInvalidate")
                    broadcastEvent("ProfileUpdated")
                    if (self?.isValid()) {
                      if (!self.ownTitles.contains(title))
                        self.ownTitles.append(title)
                      if (targetChild?.isValid())
                        targetChild["isLocked"] = "no"
                      self.updateButtons()
                    }
                  }
                )
              }
            },
            { id = title, kind = "title" }
          )
        }
      }]
      cssParams = { ["min-width"] = "1@mainMenuButtonWidth" }
    })
  }