      item.findObject("skinName").setValue(skinsView[i].skinName)
      item.findObject("imgLocked").show(!skinsView[i].isUnlocked)
    }
    this.skinsListObj["on_r_click"] = "onSkinRightClick"
    this.guiScene.setUpdatesEnabled(true, true)