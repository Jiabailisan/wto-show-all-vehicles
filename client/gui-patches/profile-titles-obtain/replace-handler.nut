  function onTitleClick(obj) {
    let title = this.getSelTitle(obj)
    if (this.isOwnTitle(title))
      this.setTitleAndGoBack(title)
  }

  function grantTitle(title, targetChild = null) {
    if (!title || title == "" || this.isOwnTitle(title))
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
              broadcastEvent("MyStatsUpdated")
              if (self?.isValid()) {
                if (!self.ownTitles.contains(title))
                  self.ownTitles.append(title)
                let itemObj = targetChild?.isValid()
                  ? targetChild
                  : self.scene.findObject("titles_list")?.findObject(title)
                if (itemObj?.isValid())
                  itemObj["isLocked"] = "no"
                self.updateButtons()
              }
            }
          )
        }
      },
      { id = title, kind = "title" }
    )
  }

  function onObtainTitle(_obj) {
    let listObj = this.scene.findObject("titles_list")
    let title = this.getSelTitle(listObj)
    this.grantTitle(title)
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
    openRightClickMenu([{
      text = loc("wto/showAllVehicles/obtainTitleItem")
      action = @() self.grantTitle(title, targetChild)
    }], this)
  }