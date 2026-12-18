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
      : (kind == "decal" ? "wto/showAllVehicles/obtainDecal" : "wto/showAllVehicles/obtainFlag")
    let resKey = decorator.id
    let unlockId = kind == "flag"
      ? ((decorator?.unlockId ?? "") != "" ? decorator.unlockId : resKey)
      : resKey
    openRightClickMenu([{
      text = loc(locKey)
      action = function() {
        wtoObtain({ id = unlockId, resourceKey = resKey, kind = kind }, function() {
          broadcastEvent("ProfileUpdated")
          broadcastEvent("UnlocksCacheInvalidate")
        })
      }
    }], this)
  }
