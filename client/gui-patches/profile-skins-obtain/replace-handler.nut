  function onSkinPreview(_obj) {
    let index = this.skinsListObj.getValue()
    let skinId = this.skinsListObj.getChild(index).id
    let decorator = getDecoratorById(skinId)
    if (decorator && canStartPreviewScene(true, true))
      defer(@() decorator.doPreview())
  }

  function onSkinRightClick(obj) {
    local skinId = obj?.id ?? ""
    local skin = skinId != "" ? this.getSkinById(skinId) : null
    if (!skin && this.skinsListObj?.isValid()) {
      let idx = this.skinsListObj.getValue()
      if (idx >= 0 && idx < this.skinsListObj.childrenCount()) {
        skinId = this.skinsListObj.getChild(idx).id
        skin = this.getSkinById(skinId)
      }
    }
    if (!skin || skin.isUnlocked)
      return
    let unlockId = (skin?.unlockId ?? "") != "" ? skin.unlockId : skin.skinId
    let resKey = skin.skinId
    let self = this
    ActionsList.open(obj, {
      handler = null
      closeOnUnhover = true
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