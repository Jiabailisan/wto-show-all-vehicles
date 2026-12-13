  function onDecorItemDoubleClick(obj) {
    let decorator = this.getDecoratorByObj(obj, this.curDecorType)
    if (!decorator)
      return

    broadcastEvent("DecorMenuItemDblClick", { decorator })
  }

  function onDecorItemRightClick(obj) {
    let decorator = this.getDecoratorByObj(obj, this.curDecorType)
    if (!decorator || decorator.id == "" || decorator.isUnlocked())
      return

    let resType = this.curDecorType?.resourceType ?? "decal"
    let kind = resType == "attachable" ? "attachable" : ((resType == "ship_flag" || resType == "flag") ? "flag" : "decal")
    let locKey = kind == "attachable" ? "wto/showAllVehicles/obtainAttachable"
      : (kind == "decal" ? "wto/showAllVehicles/obtainDecal" : "wto/showAllVehicles/obtainItem")
    let resKey = decorator.id
    let unlockId = kind == "flag"
      ? ((decorator?.unlockId ?? "") != "" ? decorator.unlockId : resKey)
      : resKey
    openRightClickMenu([{
      text = loc(locKey)
      action = function() {
        matchingApiFunc("wto_mod.show_all_vehicles.grant_unlock",
          function(resp) {
            if (resp?.ok) {
              addTask(
                char_send_action_and_load_profile("cln_upd_entitlements_full"),
                { showProgressBox = false },
                function() {
                  broadcastEvent("ProfileUpdated")
                  broadcastEvent("UnlocksCacheInvalidate")
                }
              )
            }
          },
          { id = unlockId, resourceKey = resKey, kind = kind }
        )
      }
    }], this)
  }