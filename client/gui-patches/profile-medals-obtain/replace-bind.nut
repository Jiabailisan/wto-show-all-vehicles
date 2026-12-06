    let medalsObj = this.scene.findObject("medals_zone")
    this.guiScene.replaceContentFromText(medalsObj, data, data.len(), this)
    medalsObj["on_r_click"] = "onMedalRightClick"
    this.guiScene.setUpdatesEnabled(true, true)