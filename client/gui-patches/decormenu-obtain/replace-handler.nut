  function onDecorItemDoubleClick(obj) {
    let decorator = this.getDecoratorByObj(obj, this.curDecorType)
    if (!decorator)
      return

    broadcastEvent("DecorMenuItemDblClick", { decorator })
  }

  function onDecorItemRightClick(obj) {
    let decorator = this.getDecoratorByObj(obj, this.curDecorType)
    if (!decorator || decorator.isUnlocked())
      return

    let resType = this.curDecorType?.resourceType ?? "decal"
    let kind = resType == "attachable" ? "attachable" : (resType == "ship_flag" ? "flag" : "decal")
    let locKey = kind == "attachable" ? "wto/showAllVehicles/obtainAttachable"
      : (kind == "decal" ? "wto/showAllVehicles/obtainDecal" : "wto/showAllVehicles/obtainItem")
    let unlockId = (decorator?.unlockId ?? "") != "" ? decorator.unlockId : decorator.id
    let resKey = decorator.id
    ActionsList.open(obj, {
      handler = null
      closeOnUnhover = false
      actions = [{
        actionName = "wto_obtain_decor"
        text = loc(locKey)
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
                  }
                )
              }
            },
            { id = unlockId, resourceKey = resKey, kind = kind }
          )
        }
      }]
      cssParams = { ["min-width"] = "1@mainMenuButtonWidth" }
    })
  }