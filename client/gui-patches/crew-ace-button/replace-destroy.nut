  function onDestroy() {
    this.cancelWtoAceStatus()
    if (this.wtoAceAction != null) {
      clearTimer(this.wtoAceAction.timer)
      this.wtoAceAction = null
    }
    this.resetFiltersAndFocus()
  }