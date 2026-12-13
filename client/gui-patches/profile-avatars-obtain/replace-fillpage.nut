    let contentObj = this.getContentObj(listId)
    this.guiScene.replaceContentFromText(contentObj, blk, blk.len(), this)
    contentObj["on_r_click"] = "onImageRightClick"
    contentObj.setValue(selIdx)
    this.isPageFill = false
  }

  function grantImageItem(listId, item) {
    if (!item || item?.enabled)
      return
    let isPilot = listId == "pilotIcon"
    let unlockId = item?.unlockId ?? ""
    if (unlockId == "")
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
              if (self?.isValid() && "fillPage" in self)
                self.fillPage(listId)
            }
          )
        }
      },
      { id = unlockId, kind = isPilot ? "pilot" : "frame" }
    )
  }

  function onObtainCurrentImage(_obj) {
    let option = this.getListItems()?[this.getSelIconIdx()]
    this.grantImageItem(this.currentListId, option)
  }

  function onImageRightClick(obj) {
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
    if (!targetChild?.isValid() || targetIdx < 0)
      return
    if (obj.getValue() != targetIdx)
      obj.setValue(targetIdx)
    let listId = this.currentListId
    let listData = this.getListItems(listId)
    let realIdx = this.getCurrentPage(listId) * this.itemsPerPage + targetIdx
    if (listData == null || realIdx < 0 || realIdx >= listData.len())
      return
    let item = listData[realIdx]
    if (!item || item?.enabled)
      return
    let isPilot = listId == "pilotIcon"
    let unlockId = item?.unlockId ?? ""
    if (unlockId == "")
      return
    let self = this
    openRightClickMenu([{
      text = loc(isPilot ? "wto/showAllVehicles/obtainAvatar" : "wto/showAllVehicles/obtainItem")
      action = @() self.grantImageItem(listId, item)
    }], this)
  }