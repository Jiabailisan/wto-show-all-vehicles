  let actions = getActions(params, KWARG_NON_STRICT)  
  let obtainUnit = params?.unit
  if (obtainUnit != null && !obtainUnit.isBought() && isInMenu.get() && !obtainUnit.name.endswith("__wto_ai")) {
    let obtainUnitName = obtainUnit.name
    actions.append({
      actionName   = "wto_obtain_vehicle"
      action       = function() {
        wtoObtain({ unit = obtainUnitName }, @() broadcastEvent("UnitBought", { unitName = obtainUnitName, needSelectCrew = true }))
      }
      text         = loc("wto/showAllVehicles/obtainTitle")
      show         = true
      disabled     = false
      icon         = "#ui/gameuiskin#sh_unlockachievement.svg"
      haveWarning  = false
      haveDiscount = false
      isLink       = false
      isObjective  = false
      iconRotation = 0
      isWarning    = false
      isShowDragAndDropIcon = false
      dragAndDropIconHint = null
    })
  }
  if (actions.len() == 0)
    return
