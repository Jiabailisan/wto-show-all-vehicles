    let selectedDrop = this.scene.findObject("skins_dropright")
    if (selectedDrop?.isValid() && selectedDrop.getValue() >= this.skinList.values.len())
      return
    local skinName = this.previewSkinId
