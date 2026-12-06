  function onTitleClick(obj) {
    let title = this.getSelTitle(obj)
    if (this.isOwnTitle(title))
      this.setTitleAndGoBack(title)
  }

  function onTitleRightClick(obj) {
    let title = this.getSelTitle(obj)
    if (title == "" || this.isOwnTitle(title))
      return
    let self = this
    let listObj = obj
    ActionsList.open(obj, {
      handler = null
      closeOnUnhover = true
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
                      let titleObj = listObj?.isValid() ? listObj.findObject(title) : null
                      if (titleObj?.isValid())
                        titleObj["isLocked"] = "no"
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