      item.findObject("skinName").setValue(skinsView[i].skinName)
      item.findObject("imgLocked").show(!skinsView[i].isUnlocked)
    }
    this.guiScene.setUpdatesEnabled(true, true)