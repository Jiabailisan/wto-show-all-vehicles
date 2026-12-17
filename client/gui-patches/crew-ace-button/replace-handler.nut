  function onEventSlotbarPresetLoaded(_params) {
    this.openSelectedCrew()
    this.updatePage()
  }

  function ensureWtoAceCrewButton() {
    if (!this.scene?.isValid() || this.scene.findObject("btn_wto_ace_crew") != null)
      return
    let wtoApplyBtn = this.scene.findObject("btn_apply")
    if (wtoApplyBtn == null)
      return
    let wtoBtnBlk = "Button_text {\n  id:t='btn_wto_ace_crew'\n  text:t='#wto/showAllVehicles/aceCrew'\n  tooltip:t='#wto/showAllVehicles/aceCrewTooltip'\n  on_click:t='onWtoAceCrew'\n  visualStyle:t='secondary'\n  noMargin:t='yes'\n  margin-left:t='1@frameThickPadding'\n  buttonWink {}\n  ButtonImg {}\n}"
    this.guiScene.prependWithBlk(wtoApplyBtn.getParent(), wtoBtnBlk, this)
  }

  function onWtoAceCrew() {
    if (this.wtoAceInProgress)
      return
    let wtoCrewId = this.crew?.id ?? -1
    if (wtoCrewId == -1)
      return
    this.wtoAceInProgress = true
    matchingApiFunc("wto_mod.show_all_vehicles.ace_crew",
      Callback(@(wtoResp) this.onWtoAceCrewResult(wtoResp), this),
      { crewId = wtoCrewId })
  }

  function onWtoAceCrewResult(wtoResp) {
    if (!(wtoResp?.ok ?? false)) {
      this.wtoAceInProgress = false
      showInfoMsgBox(loc("wto/showAllVehicles/aceCrewFailed"))
      return
    }
    let wtoCurCrew = this.crew
    let wtoCurUnit = this.curUnit
    let wtoTaskCreated = addTask(
      char_send_action_and_load_profile("cln_upd_entitlements_full"),
      { showProgressBox = false },
      Callback(function() {
        this.wtoAceInProgress = false
        invalidateCrewsList(true)
        broadcastEvent("CrewSkillsChanged", { crew = wtoCurCrew, unit = wtoCurUnit })
        broadcastEvent("QualificationIncreased", { crew = wtoCurCrew, unit = wtoCurUnit })
        flushSlotbarUpdate()
        showInfoMsgBox(loc("wto/showAllVehicles/aceCrewDone"))
      }, this),
      Callback(function(_err) {
        this.wtoAceInProgress = false
        showInfoMsgBox(loc("wto/showAllVehicles/aceCrewFailed"))
      }, this)
    )
    if (!wtoTaskCreated) {
      this.wtoAceInProgress = false
      showInfoMsgBox(loc("wto/showAllVehicles/aceCrewFailed"))
    }
  }
}
register_gui_handler("CrewHandler", CrewHandler)
