  function onEventSlotbarPresetLoaded(_params) {
    this.openSelectedCrew()
    this.updatePage()
  }

  function ensureWtoAceCrewButton() {
    let created = this.scene.findObject("btn_wto_ace_crew") == null
    if (created) {
      let wtoApplyBtn = this.scene.findObject("btn_apply")
      if (wtoApplyBtn == null)
        return
      let wtoBtnBlk = "Button_text {\n  id:t='btn_wto_ace_crew'\n  text:t='#wto/showAllVehicles/aceCrew'\n  tooltip:t='#wto/showAllVehicles/aceCrewTooltip'\n  on_click:t='onWtoAceCrew'\n  on_r_click:t='onWtoStopAceCrew'\n  visualStyle:t='secondary'\n  noMargin:t='yes'\n  margin-left:t='1@frameThickPadding'\n  buttonWink {}\n  ButtonImg {}\n}"
      this.guiScene.prependWithBlk(wtoApplyBtn.getParent(), wtoBtnBlk, this)
    }
    let crewId = this.crew?.id
    if (created || this.wtoAceCrewId != crewId) {
      this.wtoAceCrewId = crewId
      this.refreshWtoAceStatus()
    }
  }

  function setWtoAceLabel(key) {
    if (this.scene?.isValid())
      this.scene.findObject("btn_wto_ace_crew")?.setValue(loc($"wto/showAllVehicles/{key}"))
  }

  function cancelWtoAceStatus() {
    if (this.wtoAceStatus != null)
      clearTimer(this.wtoAceStatus.timer)
    this.wtoAceStatus = null
  }

  function refreshWtoAceStatus() {
    this.cancelWtoAceStatus()
    this.setWtoAceLabel("aceCrew")
    let crewId = this.crew?.id
    if (crewId == null || crewId == -1)
      return
    // Object identity also rejects stale replies after A -> B -> A.
    let query = { timer = null }
    this.wtoAceStatus = query
    let onTimeout = Callback(@() this.finishWtoAceStatus(query, crewId, null, true), this)
    query.timer = setTimeout(10, @() onTimeout())
    matchingApiFunc("wto_mod.show_all_vehicles.get_crew_status",
      Callback(@(resp) this.finishWtoAceStatus(query, crewId, resp), this), { crewId })
  }

  function finishWtoAceStatus(query, crewId, resp, timedOut = false) {
    if (this.wtoAceStatus != query || this.crew?.id != crewId)
      return
    this.cancelWtoAceStatus()
    if (!this.applyWtoAceStatus(crewId, resp))
      showInfoMsgBox(loc(timedOut ? "wto/showAllVehicles/timeout" : "wto/showAllVehicles/aceStatusFailed"))
  }

  function applyWtoAceStatus(crewId, resp) {
    if (resp?.ok != true || resp?.crewId != crewId
        || type(resp?.used) != "bool" || type(resp?.maintaining) != "bool")
      return false
    this.setWtoAceLabel(!resp.used ? "aceCrew" : (resp.maintaining ? "aceOn" : "aceOff"))
    return true
  }

  function onWtoAceCrew() { this.requestWtoAce(true) }
  function onWtoStopAceCrew() { this.requestWtoAce(false) }

  function requestWtoAce(maintain) {
    let crewId = this.crew?.id
    if (this.wtoAceAction != null || crewId == null || crewId == -1)
      return
    this.cancelWtoAceStatus()
    let action = { crewId, crew = this.crew, unit = this.curUnit, timer = null }
    this.wtoAceAction = action
    let onTimeout = Callback(@() this.finishWtoAce(action, "timeout", true), this)
    action.timer = setTimeout(20, @() onTimeout())
    matchingApiFunc("wto_mod.show_all_vehicles.ace_crew",
      Callback(@(resp) this.onWtoAceCrewResult(action, resp), this),
      { crewId, maintain })
  }

  function finishWtoAce(action, key, reload = false) {
    if (this.wtoAceAction != action)
      return
    clearTimer(action.timer)
    this.wtoAceAction = null
    if (this.crew?.id != action.crewId)
      return
    if (reload)
      this.refreshWtoAceStatus()
    if (key != null)
      showInfoMsgBox(loc($"wto/showAllVehicles/{key}"))
  }

  function onWtoAceCrewResult(action, resp) {
    if (this.wtoAceAction != action || action?.refreshing == true)
      return
    let partial = resp?.profileUpdated == true
    if (resp?.crewId != action.crewId || (resp?.ok != true && !partial)) {
      let errors = {
        CREW_NOT_FOUND = "crewMissing"
        INVALID_CREW = "crewMissing"
        PROFILE_NOT_SAVED = "saveFailed"
        PROFILES_NOT_READY = "notReady"
        NO_USER = "notReady"
        ACE_STORAGE_WRITE_FAILED = "aceSettingFailed"
        ACE_STORAGE_UNAVAILABLE = "aceStatusFailed"
      }
      let code = resp?.error ?? ""
      return this.finishWtoAce(action, errors?[code] ?? "aceCrewFailed", true)
    }
    if (this.crew?.id == action.crewId) {
      this.cancelWtoAceStatus()
      if (!this.applyWtoAceStatus(action.crewId, resp))
        this.refreshWtoAceStatus()
    }
    if (!partial && resp?.maintaining == false)
      return this.finishWtoAce(action, resp?.used == true ? "aceStopped" : null)
    action.refreshing <- true
    clearTimer(action.timer)
    let onRefreshTimeout = Callback(@() this.finishWtoAce(action, "refreshFailed", true), this)
    action.timer = setTimeout(20, @() onRefreshTimeout())
    let created = addTask(
      char_send_action_and_load_profile("cln_upd_entitlements_full"),
      { showProgressBox = false },
      Callback(function() {
        if (this.wtoAceAction != action)
          return
        invalidateCrewsList(true)
        broadcastEvent("CrewSkillsChanged", { crew = action.crew, unit = action.unit })
        broadcastEvent("QualificationIncreased", { crew = action.crew, unit = action.unit })
        flushSlotbarUpdate()
        this.finishWtoAce(action, partial ? "acePartial" : "aceCrewDone")
      }, this),
      Callback(@(_err) this.finishWtoAce(action, "refreshFailed"), this)
    )
    if (!created)
      this.finishWtoAce(action, "refreshFailed")
  }
}
register_gui_handler("CrewHandler", CrewHandler)
