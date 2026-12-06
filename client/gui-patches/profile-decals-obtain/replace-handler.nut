  function onBuyDecorator() {
    let decor = this.getCurrentDecal()
    if (!decor)
      return
    askPurchaseDecorator(decor, null)
  }

  function onDecalRightClick(obj) {
    let decor = this.getCurrentDecal()
    if (!decor || decor.isUnlocked())
      return
    let unlockId = (decor?.unlockId ?? "") != "" ? decor.unlockId : decor.id
    let resKey = decor.id
    let self = this
    ActionsList.open(obj, {
      handler = null
      closeOnUnhover = true
      actions = [{
        actionName = "wto_obtain_profile_decal"
        text = loc("wto/showAllVehicles/obtainDecal")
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
                    if (self?.isValid())
                      self.onDecalsCategorySelect(self.selectedCategory)
                  }
                )
              }
            },
            { id = unlockId, resourceKey = resKey, kind = "decal" }
          )
        }
      }]
      cssParams = { ["min-width"] = "1@mainMenuButtonWidth" }
    })
  }