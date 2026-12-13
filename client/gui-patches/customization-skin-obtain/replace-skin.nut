    this.renewDropright("skins_list", "skins_dropright", skinItems, curSkinIndex, "onSkinChange")
    let skinsDropObj = this.scene.findObject("skins_dropright")
    if (skinsDropObj?.isValid())
      skinsDropObj["on_r_click"] = "onSkinRightClick"
    let skinsNestObj = this.scene.findObject("skins_list")
    if (skinsNestObj?.isValid())
      skinsNestObj["on_r_click"] = "onSkinRightClick"
    this.updateSkinTooltip(curSkinId)
  }

  function grantCustomizationSkin(skinName) {
    if (!this.unit || !skinName || skinName == "" || skinName == "default" || skinName == "auto")
      return
    let sourceUnitName = this.getSkinSourceUnitName()
    let fullSkinId = getSkinId(sourceUnitName, skinName)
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
                if (self.isUnitOwn && !self.previewMode) {
                  self.applySkin(skinName, false)
                  self.updateMainGuiElements()
                } else {
                  self.updateSkinList()
                  self.updateButtons()
                }
              }
            }
          )
        }
      },
      { id = fullSkinId, resourceKey = fullSkinId, kind = "skin" }
    )
  }

  function onObtainPreviewSkin(_obj) {
    if (!this.skinList || !this.unit)
      return
    local skinName = this.previewSkinId
    if (!skinName || skinName == "") {
      let dropObj = this.scene.findObject("skins_dropright")
      let idx = dropObj?.isValid() ? dropObj.getValue() : -1
      if (idx >= 0 && idx < this.skinList.values.len())
        skinName = this.skinList.values[idx]
    }
    if (!skinName || skinName == "" || skinName == "default" || skinName == "auto")
      return
    let idx = this.skinList.values.indexof(skinName) ?? -1
    let dec = this.skinList.decorators?[idx]
    if (dec == null || dec.isUnlocked())
      return
    this.grantCustomizationSkin(skinName)
  }

  function onSkinRightClick(obj) {
    if (!this.skinList || !this.unit)
      return
    let dropObj = this.scene.findObject("skins_dropright")
    let idx = dropObj?.isValid() ? dropObj.getValue() : (obj?.isValid() ? obj.getValue() : -1)
    if (idx < 0 || idx >= this.skinList.access.len())
      return
    let access = this.skinList.access[idx]
    if (access.isOwn || access.isAutoSkin)
      return
    let skinName = this.skinList.values[idx]
    if (!skinName || skinName == "" || skinName == "default")
      return
    let self = this
    openRightClickMenu([{
      text = loc("wto/showAllVehicles/obtainSkin")
      action = @() self.grantCustomizationSkin(skinName)
    }], this)
  }