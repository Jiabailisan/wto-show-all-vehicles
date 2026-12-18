    if (medalsObj.getValue() != selectedIndex)
      medalsObj.setValue(selectedIndex)
    else
      this.onMedalSelect(medalsObj)
    this.isPageFilling = false
  }

  function onObtainCurrentMedal(_obj) {
    let obj = this.scene.findObject("medals_zone")
    if (!this.isOwnStats || !checkObj(obj))
      return
    let idx = obj.getValue()
    if (idx >= 0 && idx < obj.childrenCount())
      grantWtoMedal(obj.getChild(idx)?.id)
  }

  function onMedalRightClick(obj) {
    if (!this.isOwnStats || !checkObj(obj))
      return
    for (local i = 0; i < obj.childrenCount(); i++) {
      let child = obj.getChild(i)
      if (!child.isHovered())
        continue
      let id = child.id
      if (isUnlockOpened(id, UNLOCKABLE_MEDAL))
        return
      obj.setValue(i)
      openRightClickMenu([{ text = loc("wto/showAllVehicles/obtainMedal"),
        action = @() grantWtoMedal(id) }], this)
      return
    }
  }
