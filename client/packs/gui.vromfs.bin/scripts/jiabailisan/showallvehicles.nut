from "%globalScripts/charActionConsts.nut" import EATT_UPDATE_ENTITLEMENTS
from "%sqStdLibs/helpers/subscriptions.nut" import broadcastEvent
from "%scripts/dagui_library.nut" import *
from "%scripts/matching/api.nut" import matchingApiFunc
from "%scripts/tasker.nut" import addTask
from "%scripts/dagui_natives.nut" import char_send_action_and_load_profile
from "%scripts/sqDagui/framework/msgBox.nut" import showInfoMsgBox
from "dagor.workcycle" import setTimeout, clearTimer

// Shared across hangar and profile pages. Keep a lock until the profile refresh completes.
let pending = {}
let errors = {
  UNKNOWN_UNIT = "unknownUnit"
  INVALID_UNIT = "invalidUnit"
  UNKNOWN_UNLOCK = "unknownUnlock"
  INVALID_TITLE = "unknownUnlock"
  INVALID_RESOURCE = "invalidResource"
  INVALID_RESOURCE_KIND = "invalidResource"
  INVALID_UNLOCK_TYPE = "invalidResource"
  INVALID_UNLOCK = "invalidResource"
  INVALID_KIND = "invalidResource"
  PROFILES_NOT_READY = "notReady"
  UNLOCKS_NOT_READY = "notReady"
  NO_USER = "notReady"
  PROFILE_NOT_SAVED = "saveFailed"
}

function wtoObtain(params, onUpdated) {
  let vehicle = params?.unit != null
  let kind = vehicle ? "unit" : params.kind
  let id = vehicle ? params.unit : (params?.id ?? params?.resourceKey)
  let key = $"{kind}:{id}"
  if (key in pending)
    return
  let ticket = {}
  pending[key] <- ticket
  let active = @() pending?[key] == ticket
  local refreshing = false
  function expire() {
    if (!active())
      return
    pending.$rawdelete(key)
    showInfoMsgBox(loc(refreshing ? "wto/showAllVehicles/refreshFailed" : "wto/showAllVehicles/timeout"))
  }
  function finish(errorKey = null) {
    if (!active())
      return
    pending.$rawdelete(key)
    clearTimer(expire)
    if (errorKey != null)
      showInfoMsgBox(loc($"wto/showAllVehicles/{errorKey}"))
    else {
      broadcastEvent("ProfileUpdated", {
        taskId = -1
        action = "cln_upd_entitlements_full"
        transactionType = EATT_UPDATE_ENTITLEMENTS
      })
      onUpdated()
    }
  }
  setTimeout(15.0, expire)
  let method = vehicle ? "wto_mod.show_all_vehicles.grant" : "wto_mod.show_all_vehicles.grant_unlock"
  matchingApiFunc(method, function(resp) {
    if (!active() || refreshing)
      return
    if (!(resp?.ok ?? false)) {
      let code = resp?.error ?? ""
      finish(errors?[code] ?? "grantFailed")
      return
    }
    refreshing = true
    clearTimer(expire)
    setTimeout(15.0, expire)
    let task = char_send_action_and_load_profile("cln_upd_entitlements_full")
    if (!addTask(task, { showProgressBox = false, showErrorMessageBox = false },
        @() finish(), @(_err) finish("refreshFailed")))
      finish("refreshFailed")
  }, params)
}

return { wtoObtain }
