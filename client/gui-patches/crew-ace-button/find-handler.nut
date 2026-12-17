  function onEventSlotbarPresetLoaded(_params) {
    this.openSelectedCrew()
    this.updatePage()
  }
}
register_gui_handler("CrewHandler", CrewHandler)
