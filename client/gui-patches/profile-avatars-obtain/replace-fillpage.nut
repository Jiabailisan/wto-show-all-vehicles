    let contentObj = this.getContentObj(listId)
    this.guiScene.replaceContentFromText(contentObj, blk, blk.len(), this)
    contentObj["on_r_click"] = "onImageRightClick"
    contentObj.setValue(selIdx)
    this.isPageFill = false
  }

  function onImageRightClick(obj) {
    if (!obj?.isValid())
      return
    let idx = obj.getValue()
    let listData = this.getListItems()
    let realIdx = this.getCurrentPage() * this.itemsPerPage + idx
    if (idx < 0 || realIdx < 0 || realIdx >= listData.len())
      return
    let item = listData[realIdx]
    if (!item || item?.enabled)
      return
    let isPilot = this.currentListId == "pilotIcon"
    let unlockId = isPilot ? (item?.unlockId ?? "") : (item?.id ?? "")
    if (unlockId == "")
      return
    let self = this
    ActionsList.open(obj, {
      handler = null
      closeOnUnhover = true
      actions = [{
        actionName = "wto_obtain_avatar"
        text = loc(isPilot ? "wto/showAllVehicles/obtainAvatar" : "wto/showAllVehicles/obtainItem")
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
                      self.init()
                  }
                )
              }
            },
            { id = unlockId, kind = isPilot ? "pilot" : "frame" }
          )
        }
      }]
      cssParams = { ["min-width"] = "1@mainMenuButtonWidth" }
    })
  }