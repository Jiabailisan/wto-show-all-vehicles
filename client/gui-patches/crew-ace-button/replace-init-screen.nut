  function initMainParams(reloadSkills = true) {
    if (!this.scene?.isValid())
      return

    this.ensureWtoAceCrewButton()
