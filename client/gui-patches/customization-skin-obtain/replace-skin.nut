    this.renewDropright("skins_list", "skins_dropright", skinItems, curSkinIndex, "onSkinChange")
    let skinsDropObj = this.scene.findObject("skins_dropright")
    if (skinsDropObj?.isValid())
      skinsDropObj["on_r_click"] = "onSkinRightClick"
    this.updateSkinTooltip(curSkinId)
  }

  function onSkinRightClick(obj) {
    if (!obj?.isValid() || !this.skinList || !this.unit)
      return
    let idx = obj.getValue()
    if (idx < 0 || idx >= this.skinList.access.len())
      return
    let access = this.skinList.access[idx]
    if (access.isOwn || access.isAutoSkin)
      return
    let skinName = this.skinList.values[idx]
    if (!skinName || skinName == "" || skinName == "default")
      return
    let fullSkinId = getSkinId(this.unit.name, skinName)
    let unlockId = (access?.unlockId ?? "") != "" ? access.unlockId : fullSkinId
    let self = this
    ActionsList.open(obj, {
      handler = null
      closeOnUnhover = false
      actions = [{
        actionName = "wto_obtain_skin"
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
                      self.updateSkinList()
                      self.updateButtons()
                    }
                  }
                )
              }
            },
            { id = unlockId, resourceKey = fullSkinId, kind = "skin" }
          )
        }
      }]
      cssParams = { ["min-width"] = "1@mainMenuButtonWidth" }
    })
  }