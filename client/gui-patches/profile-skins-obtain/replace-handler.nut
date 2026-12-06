  function onSkinPreview(_obj) {
    let index = this.skinsListObj.getValue()
    let skinId = this.skinsListObj.getChild(index).id
    let decorator = getDecoratorById(skinId)
    if (decorator && canStartPreviewScene(true, true))
      defer(@() decorator.doPreview())
  }

  function onSkinRightClick(obj) {
    local targetChild = null
    local targetIdx = -1
    if (this.skinsListObj?.isValid()) {
      for (local i = 0; i < this.skinsListObj.childrenCount(); i++) {
        let ch = this.skinsListObj.getChild(i)
        if (ch?.isValid() && ch.isVisible() && ch.isHovered()) {
          targetChild = ch
          targetIdx = i
          break
        }
      }
    }
    if (targetChild == null && obj?.isValid() && this.getSkinById(obj?.id ?? "") != null)
      targetChild = obj
    if (targetChild == null && this.skinsListObj?.isValid()) {
      let v = this.skinsListObj.getValue()
      if (v >= 0 && v < this.skinsListObj.childrenCount()) {
        targetIdx = v
        targetChild = this.skinsListObj.getChild(v)
      }
    }
    if (targetIdx >= 0 && this.skinsListObj?.isValid() && this.skinsListObj.getValue() != targetIdx)
      this.skinsListObj.setValue(targetIdx)
    let skinId = targetChild?.isValid() ? (targetChild?.id ?? "") : ""
    let skin = skinId != "" ? this.getSkinById(skinId) : null
    if (!skin || skin.isUnlocked)
      return
    let unlockId = (skin?.unlockId ?? "") != "" ? skin.unlockId : skin.skinId
    let resKey = skin.skinId
    let self = this
    ActionsList.open(targetChild ?? obj, {
      handler = null
      closeOnUnhover = false
      actions = [{
        actionName = "wto_obtain_profile_skin"
        text = loc("wto/showAllVehicles/obtainSkin")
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
                    if (self?.isValid()) {
                      self.prepareSkins()
                      self.onSkinsCategorySelect(self.selectedCategory)
                    }
                  }
                )
              }
            },
            { id = unlockId, resourceKey = resKey, kind = "skin" }
          )
        }
      }]
      cssParams = { ["min-width"] = "1@mainMenuButtonWidth" }
    })
  }