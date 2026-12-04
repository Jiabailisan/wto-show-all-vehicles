  let actions = getActions(params, KWARG_NON_STRICT)  
  let obtainUnit = params?.unit
  if (obtainUnit != null && !obtainUnit.isBought() && isInMenu.get() && !obtainUnit.name.endswith("__wto_ai")) {
    let obtainUnitName = obtainUnit.name
    actions.append({
      actionName   = "wto_obtain_vehicle"
      action       = function() {
        matchingApiFunc("wto_mod.show_all_vehicles.grant",
          function(resp) {
            if (resp?.ok) {
              addTask(
                char_send_action_and_load_profile("cln_upd_entitlements_full"),
                { showProgressBox = false },
                @() broadcastEvent("UnitBought", { unitName = obtainUnitName, needSelectCrew = true })
              )
            }
          },
          { unit = obtainUnitName }
        )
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